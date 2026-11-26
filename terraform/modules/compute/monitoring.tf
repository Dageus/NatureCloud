resource "aws_cloudwatch_log_group" "app_logs" {
  name              = "/aws/ec2/nature-worker-logs"
  retention_in_days = 7
}
