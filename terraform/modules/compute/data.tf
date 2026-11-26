data "aws_ami" "latest_worker" {
  most_recent = true
  owners      = ["self"]

filter {
    name   = "name"
    values = ["nature-app-worker-${var.app_version}-*"]
  }
}
