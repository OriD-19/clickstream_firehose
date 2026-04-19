variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "us-east-1"
}

variable "stage_name" {
  description = "API Gateway stage name"
  type        = string
  default     = "prod"
}

variable "lambda_package_path" {
  description = "Path to the Lambda deployment zip"
  type        = string
  default     = "../lambda/function.zip"
}
