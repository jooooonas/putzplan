resource "aws_cloudwatch_event_rule" "tuesday_night_trigger" {
  name                = "tuesday_night_event"
  schedule_expression = "cron(0 23 ? * TUE *)" # Every Tuesday at 10 PM UTC
}

resource "aws_cloudwatch_event_target" "lambda_trigger" {
  rule      = aws_cloudwatch_event_rule.tuesday_night_trigger.name
  target_id = "lambda"
  arn       = var.weekly_task_lambda_arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = var.weekly_task_lambda_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.tuesday_night_trigger.arn
}
