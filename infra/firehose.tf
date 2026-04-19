resource "aws_s3_bucket" "clickstream" {
  bucket        = "clickstream-firehose-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "clickstream" {
  bucket = aws_s3_bucket.clickstream.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_kinesis_firehose_delivery_stream" "clickstream" {
  name        = "clickstream-delivery-stream"
  destination = "extended_s3"

  extended_s3_configuration {
    role_arn           = aws_iam_role.firehose_delivery.arn
    bucket_arn         = aws_s3_bucket.clickstream.arn
    buffering_size     = 128
    buffering_interval = 300
    compression_format = "UNCOMPRESSED"

    prefix              = "events/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/hour=!{timestamp:HH}/"
    error_output_prefix = "errors/!{firehose:error-output-type}/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/"

    data_format_conversion_configuration {
      enabled = true

      input_format_configuration {
        deserializer {
          open_x_json_ser_de {}
        }
      }

      output_format_configuration {
        serializer {
          parquet_ser_de {}
        }
      }

      schema_configuration {
        database_name = aws_glue_catalog_database.clickstream_db.name
        table_name    = aws_glue_catalog_table.clickstream_events.name
        region        = var.aws_region
        role_arn      = aws_iam_role.firehose_delivery.arn
        version_id    = "LATEST"
      }
    }
  }

  depends_on = [
    aws_glue_catalog_table.clickstream_events,
    aws_iam_role_policy.firehose_delivery_access,
    time_sleep.wait_for_firehose_role
  ]
}
