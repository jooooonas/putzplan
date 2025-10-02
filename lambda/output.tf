output "weekly_task_lambda_arn" {
  value = aws_lambda_function.weekly_task.arn
}

output "weekly_task_lambda_name" {
  value = aws_lambda_function.weekly_task.function_name
}

output "lambda_endpoint" {
  value = aws_apigatewayv2_api.cleaning_api.api_endpoint
}

output "api_secret_key" {
  value       = random_password.api_secret.result
  sensitive   = true
  description = "API Key for authenticating requests - use this in CloudFront custom headers"
}

output "api_gateway_url" {
  value = "${aws_apigatewayv2_api.cleaning_api.id}.execute-api.${var.region}.amazonaws.com"
}
