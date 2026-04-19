resource "aws_glue_catalog_database" "clickstream_db" {
  name = "clickstream_db"
}

resource "aws_glue_catalog_table" "clickstream_events" {
  name          = "clickstream_events"
  database_name = aws_glue_catalog_database.clickstream_db.name
  table_type    = "EXTERNAL_TABLE"

  parameters = {
    EXTERNAL = "TRUE"
  }

  storage_descriptor {
    location      = "s3://${aws_s3_bucket.clickstream.bucket}/events/"
    input_format  = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetOutputFormat"

    ser_de_info {
      serialization_library = "org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe"
    }

    columns {
      name = "event_type"
      type = "string"
    }

    columns {
      name = "device"
      type = "struct<type:string,os:string,browser:string>"
    }

    columns {
      name = "url"
      type = "string"
    }

    columns {
      name = "timestamp"
      type = "string"
    }
  }
}
