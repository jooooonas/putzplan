terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.16"
    }
  }
  backend "s3" {
    bucket  = "terraform-state-471112892347"
    key     = "dev/terraform.tfstate" # like a path in S3
    region  = "eu-central-1"
    encrypt = true

  }
}

provider "aws" {
  region = "eu-central-1"
}

data "aws_region" "current" {}

module "s3" {
  source             = "./s3"
  website_files_path = "${path.module}/src/website"
  lambda_endpoint    = module.lambda.lambda_endpoint
  metadata_filename  = var.metadata_filename
}

module "cfd" {
  source                     = "./cfd"
  bucket_domain              = module.s3.s3_domain
  aws_s3_bucket_putzplan_arn = module.s3.s3_arn
  aws_s3_bucket_putzplan_id  = module.s3.s3_id
  key_group_id               = var.key_group_cloudfront
  api_gateway_url            = module.lambda.api_gateway_url
  api_secret                 = module.lambda.api_secret_key
}

module "dynamo" {
  source = "./dynamodb"
}

module "lambda" {
  source                     = "./lambda"
  dynamo_table_name          = module.dynamo.dynamo_table_name
  manage_putz_lambda_path    = "${path.module}/src/backend_lambda"
  weekly_tuesday_lambda_path = "${path.module}/src/weekly_tuesday_lambda"
  authorizer_lambda_path     = "${path.module}/src/authorizer_lambda"
  dynamo_table_arn           = module.dynamo.dynamo_table_arn
  s3_bucket_url              = module.s3.s3_endpoint
  metadata_bucket_arn        = module.s3.metadata_bucket_arn
  metadata_bucket_name       = module.s3.metadata_bucket_name
  metadata_json_filepath     = var.metadata_filename
  region                     = data.aws_region.current.name
}

module "eventbridge" {
  source                  = "./eventbridge"
  weekly_task_lambda_arn  = module.lambda.weekly_task_lambda_arn
  weekly_task_lambda_name = module.lambda.weekly_task_lambda_name
}
