output "api_invoke_url" {
  description = "Full invoke URL for the /events POST endpoint"
  value       = "https://${aws_api_gateway_rest_api.event_ingest.id}.execute-api.${var.aws_region}.amazonaws.com/${aws_api_gateway_stage.prod.stage_name}/events"
}

output "firehose_stream_name" {
  description = "Name of the Firehose delivery stream"
  value       = aws_kinesis_firehose_delivery_stream.clickstream.name
}

output "lambda_function_name" {
  description = "Name of the deployed Lambda function"
  value       = aws_lambda_function.event_ingest.function_name
}

output "glue_database" {
  description = "Glue database name"
  value       = aws_glue_catalog_database.clickstream_db.name
}

output "glue_table" {
  description = "Glue table name"
  value       = aws_glue_catalog_table.clickstream_events.name
}
