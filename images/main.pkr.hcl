locals {
  instance_type = ssm("/project/instance_type")
}

source "amazon-ebs" "java_worker" {
  ami_name      = "nature-app-worker-{{timestamp}}"
  instance_type = "t3.medium"
  region        = "us-east-1"

  source_ami_filter {
    filters = {
      name                = "al2023-ami-2023.*-x86_64"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["amazon"]
  }

  ssh_username = "ec2-user"
}

build {
  sources = ["source.amazon-ebs.java_worker"]

provisioner "shell" {
    inline = [
      "sudo yum update -y",
      "sudo yum install -y docker",
      "sudo systemctl enable docker",
      "sudo systemctl start docker",

      "sudo docker pull your-dockerhub-user/fractal-app:latest",
      "sudo docker pull your-dockerhub-user/dna-app:latest"
    ]
  }
}
