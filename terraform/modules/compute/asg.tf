resource "aws_autoscaling_group" "app_asg" {
  name                = "nature-app-asg"
  vpc_zone_identifier = [var.private_subnet_id] # Put workers in private subnet!
  max_size            = 5
  min_size            = 2
  desired_capacity    = 2

  health_check_type         = "ELB"
  health_check_grace_period = 300 # Gives Docker time to start before ALB checks health

  # Automatically registers new instances to the Load Balancer
  target_group_arns = [aws_lb_target_group.app_tg.arn]

  launch_template {
    id      = aws_launch_template.worker_lt.id
    version = "$Latest"
  }

  # Ensure the ASG waits for the Target Group to exist
  depends_on = [aws_lb_target_group.app_tg]
}

resource "aws_autoscaling_policy" "cpu_target_tracking" {
  name                   = "cpu-target-tracking-policy"
  autoscaling_group_name = aws_autoscaling_group.app_asg.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 60.0 # Scale out if CPU goes above 60%
  }
}
