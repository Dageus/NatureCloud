resource "aws_lb" "app_lb" {
  name               = "nature-app-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.lb_sg_id]
  subnets            = [var.public_subnet_id]
}

resource "aws_lb_target_group" "app_tg" {
  name     = "nature-app-tg"
  port     = var.java_app_port // TODO:
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/"     # Ensure your RootHandler() returns a 200 OK!
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.app_lb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }
}
