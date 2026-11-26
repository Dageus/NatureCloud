source "amazon-ebs" "worker" {
  region        = var.region
  instance_type = "t3.medium"
  ami_name      = "nature-worker-${var.app_version}"
  
  source_ami_filter {
    filters = {
      name                = "al2023-ami-*-x86_64"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["amazon"]
  }
  ssh_username = "ec2-user"
}
