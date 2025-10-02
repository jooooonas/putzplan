resource "aws_dynamodb_table" "putzplan" {
  name         = "putzplan_history"
  billing_mode = "PAY_PER_REQUEST" # On-demand, no need to worry about provisioning capacity
  hash_key     = "duty_date"
  range_key    = "room_name"    

  attribute {
    name = "room_name"
    type = "S" # String
  }

  attribute {
    name = "duty_date"
    type = "S" # String
  }

  tags = {
    "Environment" = "Dev"
  }
}
