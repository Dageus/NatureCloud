resource "aws_dynamodb_table" "metrics_table" {
  name         = "nature-app-metrics" # Or use a variable if preferred
  billing_mode = "PAY_PER_REQUEST"

  hash_key = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Name = "MetricsTable"
  }
}
