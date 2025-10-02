variable "dynamo_table_name" {
  type        = string
  description = "name of the dynamo table that contains putz data"
}

variable "manage_putz_lambda_path" {
  type        = string
  description = "Path leading to the python file which serves all http requests"
}

variable "weekly_tuesday_lambda_path" {
  type        = string
  description = "Path leading to the python file which checks the deadline each tuesday"
}

variable "authorizer_lambda_path" {
  type        = string
  description = "Path leading to the python file which authorizes api calls to the other api gateway"
}

variable "dynamo_table_arn" {
  type        = string
  description = "ARN of DynamoDB table that contains putzplan data"
}

variable "s3_bucket_url" {
  type        = string
  description = "http-url of the bucket which hosts the static website"
}

# variable "cloudfront_url" {
#   type        = string
#   description = "http-url of the cloudfront distribution"
# }

variable "metadata_bucket_arn" {
  type        = string
  description = "ARN of the bucket containing the metadata file"
}

variable "metadata_bucket_name" {
  type        = string
  description = "Name of the bucket containing metadata file"
}

variable "metadata_json_filepath" {
  type        = string
  description = "path to metadata file within the given bucket"
}

variable "region" {
  type        = string
  description = "Region in which resources are deployed, e.g. to create API gateway execution url"
}
