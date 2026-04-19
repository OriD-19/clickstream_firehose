package main

import (
	"context"
	"encoding/json"
	"fmt"
	"os"
	"time"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-lambda-go/lambda"
	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/service/firehose"
	"github.com/aws/aws-sdk-go-v2/service/firehose/types"
)

type Payload struct {
	EventType string `json:"event_type"`
	Device    struct {
		Type    string `json:"type"`
		OS      string `json:"os"`
		Browser string `json:"browser"`
	} `json:"device"`
	URL       string `json:"url"`
	Timestamp string `json:"timestamp"`
}

var firehoseClient *firehose.Client
var firehoseStreamName string

// the init function is actually shared between invocations on the same
// execution environment. This means that variables initialized in here
// need to be concurrent-/thread-safe (and, preferrably, stateless).
func init() {
	cfg, err := config.LoadDefaultConfig(context.Background())

	if err != nil {
		panic(err)
	}

	firehoseClient = firehose.NewFromConfig(cfg)
	firehoseStreamName = os.Getenv("FIREHOSE_STREAM_NAME")
	if firehoseStreamName == "" {
		firehoseStreamName = "clickstream-delivery-stream"
	}
}

func handler(ctx context.Context, req events.APIGatewayProxyRequest) (events.APIGatewayProxyResponse, error) {
	var payload Payload
	if err := json.Unmarshal([]byte(req.Body), &payload); err != nil {
		return errorResponse(400, "invalid payload"), nil
	}

	// add timestamp to enrich the payload
	payload.Timestamp = time.Now().Format(time.RFC3339)

	firehosePayload, _ := json.Marshal(payload)
	firehosePayload = append(firehosePayload, '\n')

	_, err := firehoseClient.PutRecord(ctx, &firehose.PutRecordInput{
		DeliveryStreamName: aws.String(firehoseStreamName),
		Record: &types.Record{
			Data: firehosePayload,
		},
	})

	if err != nil {
		return errorResponse(500, fmt.Sprintf("failed to send to firehose: %v", err)), nil
	}

	return events.APIGatewayProxyResponse{
		StatusCode: 200,
		Headers:    map[string]string{"Content-Type": "application/json"},
		Body:       "ok",
	}, nil
}

func errorResponse(code int, msg string) events.APIGatewayProxyResponse {
	b, _ := json.Marshal(map[string]string{"error": msg})
	return events.APIGatewayProxyResponse{
		StatusCode: code,
		Headers:    map[string]string{"Content-Type": "application/json"},
		Body:       string(b),
	}
}

func main() {
	lambda.Start(handler)
}
