variable "api_secret" {
  type        = string
  description = "randomly generated password to authorize incoming requests"
  sensitive   = true
}

variable "bucket_domain" {
  type        = string
  description = "The regional bucket domain name of the bucket that hosts the static website"
}

variable "aws_s3_bucket_putzplan_arn" {
  type        = string
  description = "ARN of the bucket where to deploy the static website"
}

variable "aws_s3_bucket_putzplan_id" {
  type        = string
  description = "ID of the bucket where to deploy the static websitet"
}
variable "key_group_id" {
  type        = string
  description = "ID of a key group of keys that are trusted for signed URLs"
}

variable "api_gateway_url" {
  type        = string
  description = "Endpoint of the API gateway associated with the lambda"
}
