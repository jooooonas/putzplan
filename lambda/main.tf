# Generate a random secret for API authentication
resource "random_password" "api_secret" {
  length  = 32
  special = true
}

# Store the secret in AWS Secrets Manager
resource "aws_secretsmanager_secret" "api_key" {
  name = "cleaning-api-secret-key"
}

resource "aws_secretsmanager_secret_version" "api_key" {
  secret_id     = aws_secretsmanager_secret.api_key.id
  secret_string = random_password.api_secret.result
}

###########
#   IAM   #
###########

resource "aws_iam_role" "lambda_exec_role" {
  name = "lambda_exec_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_policy" "lambda_dynamodb_access" {
  name        = "lambda-dynamodb-access-policy"
  description = "Allow Lambda to access putz-tracker table"
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:DeleteItem",
          "dynamodb:Query"
        ],
        Resource = var.dynamo_table_arn
      },
      {
        Effect = "Allow",
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ],
        Resource = ["${var.metadata_bucket_arn}/*", "${var.metadata_bucket_arn}"]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_dynamodb_access_attach" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = aws_iam_policy.lambda_dynamodb_access.arn
}

# Grant authorizer access to Secrets Manager
resource "aws_iam_policy" "authorizer_secrets_access" {
  name = "api-authorizer-secrets-access"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "secretsmanager:GetSecretValue"
        ],
        Resource = aws_secretsmanager_secret.api_key.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "authorizer_secrets_attach" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = aws_iam_policy.authorizer_secrets_access.arn
}

# zip file of python script
data "archive_file" "manage_putz_data" {
  type        = "zip"
  source_dir  = var.manage_putz_lambda_path
  output_path = "${path.module}/builds/manage_putz_data/lambda.zip"
}

data "archive_file" "weekly_tuesday_check" {
  type        = "zip"
  source_dir  = var.weekly_tuesday_lambda_path
  output_path = "${path.module}/builds/weekly_tuesday/lambda.zip"
}

data "archive_file" "api_authorizer" {
  type        = "zip"
  source_dir  = var.authorizer_lambda_path
  output_path = "${path.module}/builds/api_authorizer/lambda.zip"
}

# Create Lambda functions
resource "aws_lambda_function" "manage_putz_data_lambda" {
  filename         = data.archive_file.manage_putz_data.output_path
  function_name    = "manage_putz_data_function"
  handler          = "manage_putz_data.distribute_task"
  runtime          = "python3.10"
  role             = aws_iam_role.lambda_exec_role.arn
  source_code_hash = data.archive_file.manage_putz_data.output_base64sha256

  environment {
    variables = {
      DYNAMODB_TABLE      = var.dynamo_table_name
      METADATA_BUCKET     = var.metadata_bucket_name
      METADATA_OBJECT_KEY = var.metadata_json_filepath
    }
  }
}

resource "aws_lambda_function" "weekly_task" {
  function_name = "weekly_tuesday_lambda"
  role          = aws_iam_role.lambda_exec_role.arn
  handler       = "weekly_tuesday.lambda_handler"
  runtime       = "python3.10"

  filename         = data.archive_file.weekly_tuesday_check.output_path
  source_code_hash = data.archive_file.weekly_tuesday_check.output_base64sha256

  environment {
    variables = {
      DYNAMODB_TABLE      = var.dynamo_table_name
      METADATA_BUCKET     = var.metadata_bucket_name
      METADATA_OBJECT_KEY = var.metadata_json_filepath
    }
  }
}

resource "aws_lambda_function" "api_authorizer" {
  function_name = "api_gateway_authorizer"
  role          = aws_iam_role.lambda_exec_role.arn
  handler       = "authorizer.lambda_handler"
  runtime       = "python3.10"

  filename         = data.archive_file.api_authorizer.output_path
  source_code_hash = data.archive_file.api_authorizer.output_base64sha256

  environment {
    variables = {
      SECRET_NAME = aws_secretsmanager_secret.api_key.name
    }
  }
}

# Create API Gateway to expose the Lambda
resource "aws_apigatewayv2_api" "cleaning_api" {
  name          = "CleaningAPI"
  protocol_type = "HTTP"
  cors_configuration {
    # allow_origins  = ["http://${var.s3_bucket_url}", "https://${var.cloudfront_url}"]
    allow_origins  = ["*"]
    allow_methods  = ["GET", "POST", "OPTIONS", "DELETE"]
    allow_headers  = ["Content-Type"]
    expose_headers = ["Content-Type"]
    max_age        = 3600
  }
}

# Create the Lambda authorizer
resource "aws_apigatewayv2_authorizer" "lambda_authorizer" {
  api_id           = aws_apigatewayv2_api.cleaning_api.id
  authorizer_type  = "REQUEST"
  authorizer_uri   = aws_lambda_function.api_authorizer.invoke_arn
  name             = "lambda-authorizer"
  identity_sources = ["$request.header.X-API-Key"]

  authorizer_payload_format_version = "2.0"
  enable_simple_responses           = true
}

resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id                 = aws_apigatewayv2_api.cleaning_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.manage_putz_data_lambda.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "add_entry_route" {
  api_id    = aws_apigatewayv2_api.cleaning_api.id
  route_key = "POST /api/add_entry"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"

  authorization_type = "CUSTOM"
  authorizer_id      = aws_apigatewayv2_authorizer.lambda_authorizer.id
}

resource "aws_apigatewayv2_route" "delete_entry_route" {
  api_id    = aws_apigatewayv2_api.cleaning_api.id
  route_key = "POST /api/delete_entry"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"

  authorization_type = "CUSTOM"
  authorizer_id      = aws_apigatewayv2_authorizer.lambda_authorizer.id
}

resource "aws_apigatewayv2_integration" "get_lambda_integration" {
  api_id                 = aws_apigatewayv2_api.cleaning_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.manage_putz_data_lambda.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "get_entries_route" {
  api_id    = aws_apigatewayv2_api.cleaning_api.id
  route_key = "GET /api/entries"
  target    = "integrations/${aws_apigatewayv2_integration.get_lambda_integration.id}"

  authorization_type = "CUSTOM"
  authorizer_id      = aws_apigatewayv2_authorizer.lambda_authorizer.id
}

resource "aws_apigatewayv2_route" "get_metadata_route" {
  api_id    = aws_apigatewayv2_api.cleaning_api.id
  route_key = "GET /api/metadata"
  target    = "integrations/${aws_apigatewayv2_integration.get_lambda_integration.id}"

  authorization_type = "CUSTOM"
  authorizer_id      = aws_apigatewayv2_authorizer.lambda_authorizer.id
}


resource "aws_apigatewayv2_stage" "default_stage" {
  api_id      = aws_apigatewayv2_api.cleaning_api.id
  name        = "$default"
  auto_deploy = true
}

resource "aws_lambda_permission" "api_invoke_permission" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.manage_putz_data_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.cleaning_api.execution_arn}/*/*"
}


resource "aws_lambda_permission" "authorizer_permission" {
  statement_id  = "AllowAPIGatewayInvokeAuthorizer"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.api_authorizer.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.cleaning_api.execution_arn}/*"
}
