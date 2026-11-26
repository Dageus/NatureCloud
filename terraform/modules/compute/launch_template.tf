resource "aws_placement_group" "app" {
  name     = "nature-cloud-pg"
  strategy = var.placement_group
}

resource "aws_launch_template" "worker_lt" {
  name_prefix   = "worker-template-"
  image_id = data.aws_ami.latest_worker.id
  instance_type = var.instance_type

  vpc_security_group_ids = [var.worker_sg_id]

  iam_instance_profile {
    name = aws_iam_instance_profile.worker_profile.name
  }

  placement {
    group_name = aws_placement_group.app.name
  }

  tag_specifications {
    resource_type = "instance"
    tags = { Name = "Worker" }
  }

  lifecycle {
    create_before_destroy = true
  }

  user_data = base64encode(<<-EOF
    #!/bin/bash
    systemctl start docker
    docker run -d -p ${var.app_port}:${var.app_port} Dageus/nature-app:latest
    EOF
  )
}
