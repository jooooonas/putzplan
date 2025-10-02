variable "website_files_path" {
  type        = string
  description = "path leading to all files to be uploaded to s3 bucket for static website hosting"
}

variable "lambda_endpoint" {
  type        = string
  description = "endpoint of the gateway to access the lambda function"
}
