locals {
  common_tags = {
    Project     = var.github_repo
    Purpose     = "image-build"
    Environment = var.env
    ManagedBy   = "packer"
    AppVersion  = var.app_version
    GitSha      = var.git_sha
    JavaVersion = var.java_version
    SourceAMI   = "{{ .SourceAMI }}"
    Component   = "workers"
    Repo        = "https://github.com/${var.github_org}/${var.github_repo}"
  }
}

source "amazon-ebs" "worker" {
  ami_name      = "nature-worker-${var.app_version}-${formatdate("YYYYMMDDhhmmss", timestamp())}"
  instance_type = "t3.micro"
  region        = var.region

  source_ami_filter {
    filters = {
      name                = "al2023-ami-2023.*-kernel-6.18-x86_64"
      architecture        = "x86_64"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["amazon"]
  }

  ssh_username = "ec2-user"

  # only trust the IP that runs packer run
  temporary_security_group_source_public_ip = true
  # hardening
  imds_support = "v2.0"

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tags          = local.common_tags
  snapshot_tags = local.common_tags
  run_tags      = local.common_tags

  deprecate_at = timeadd(timestamp(), "2160h")
}
