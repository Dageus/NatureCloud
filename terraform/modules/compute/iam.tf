resource "aws_iam_role" "worker_role" {
  name = "nature-worker-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.worker_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "cloudwatch_core" {
  role       = aws_iam_role.worker_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_instance_profile" "worker_profile" {
  name = "nature-app-worker-profile"
  role = aws_iam_role.worker_role.name
}

resource "aws_iam_policy" "worker_dynamodb_policy" {
  name        = "nature-worker-dynamodb-policy"
  description = "Allow EC2 instances to write Javassist metrics to DynamoDB"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "dynamodb:PutItem",
        "dynamodb:UpdateItem",
        "dynamodb:BatchWriteItem"
      ]
      Resource = aws_dynamodb_table.metrics_table.arn
    }]
  })
}

resource "aws_iam_role_policy_attachment" "worker_dynamodb_attach" {
  role       = aws_iam_role.worker_role.name
  policy_arn = aws_iam_policy.worker_dynamodb_policy.arn
}
