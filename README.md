# Serverless Clickstream Processing System

This project implements a serverless clickstream processing system using AWS services. The system ingests clickstream data, processes it in real-time, and stores the results for analysis.

![Architecture Diagram](clickstream_firehose_diagram.png)

## AWS Services Used
- **Amazon Kinesis Data Firehose**: For real-time data ingestion and delivery to storage.
- **AWS Lambda**: For processing the ingested data via API Gateway.
- **Amazon S3**: For storing the processed data in Parquet format.
- **Amazon Athena**: For querying the stored data in S3.
- **AWS API Gateway**: For exposing the Lambda function as an API endpoint.

### Important Considerations

- The integration with API Gateway and Lambda is just a way of simulating a real-life API for a web application. In a production environment, you may use a service like Kinesis Data Streams for better throughput control and durability of the events.
- The Lambda function is written in Go, it already supports **parallelism** by default. This means that if there are multiple events being ingested at the same time, the Lambda function will process them concurrently, improving the overall performance of the system.
- However, for better performance, consider using `PutRecordBatch` instead of the plain `PutRecord` method in the Lambda function. This allows you to send multiple records in a single API call, reducing the number of calls and improving throughput.

## Setup Instructions
1. Clone the repository and navigate to the project directory.
2. Setup Terraform credentials via AWS CLI or environment variables.
3. Inside the `/infra` directory, run `terraform init` to initialize the Terraform configuration.
4. Run `terraform apply` to create the necessary AWS resources.
5. After the infrastructure is set up, you can test the API endpoint by sending POST requests with clickstream data to the API Gateway URL.

You can also configure some parameters directly in the IaC infrastructure code, such as the S3 bucket name, Kinesis Firehose delivery stream name, and Lambda function settings. 
One important setting to note is the *Buffer Interval* and *Buffer Size* in Firehose, since this will determine how often the data is delivered to S3. Adjust these settings based on your expected traffic and latency requirements.

### Sample Clickstream Data
```json
{
  "event_type": "nav-to-checkout",
  "device": {
    "type": "mobile",
    "os": "ios",
    "browser": "Safari"
  },
  "url": "https://example.com/checkout"
}
```
