resource "aws_lambda_function" "event_ingest" {
  function_name = "event-ingest-api"
  role          = aws_iam_role.event_ingest_api.arn
  runtime       = "provided.al2023"
  handler       = "bootstrap"
  architectures = ["x86_64"]
  timeout       = 10
  memory_size   = 128

  filename         = var.lambda_package_path
  source_code_hash = filebase64sha256(var.lambda_package_path)

  environment {
    variables = {
      FIREHOSE_STREAM_NAME = aws_kinesis_firehose_delivery_stream.clickstream.name
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_basic_execution,
    aws_iam_role_policy.lambda_firehose_put_record
  ]
}
