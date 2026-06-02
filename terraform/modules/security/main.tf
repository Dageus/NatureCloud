# The Load Balancer Security Group (Public)
resource "aws_security_group" "lb_sg" {
  name        = "load-balancer-sg"
  description = "Allow HTTP traffic from the internet"
  vpc_id      = var.vpc_id

  tags = { Name = "LB-SG" }
}

resource "aws_vpc_security_group_ingress_rule" "lb_http_in" {
  security_group_id = aws_security_group.lb_sg.id
  description       = "Allow HTTP from internet"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "lb_all_out" {
  security_group_id = aws_security_group.lb_sg.id
  ip_protocol       = "-1" # semantically equivalent to "all"
  cidr_ipv4         = "0.0.0.0/0"
}

# The Worker Node Security Group (Private)

resource "aws_security_group" "worker_sg" {
  name        = "worker-node-sg"
  description = "Container for Worker Node rules"
  vpc_id      = var.vpc_id

  tags = { Name = "Worker-SG" }
}

resource "aws_vpc_security_group_ingress_rule" "worker_app_in" {
  security_group_id            = aws_security_group.worker_sg.id
  description                  = "Allow traffic from LB Security Group"
  from_port                    = 8000
  to_port                      = 8000
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.lb_sg.id # The "Chaining"
}

resource "aws_vpc_security_group_egress_rule" "worker_all_out" {
  security_group_id = aws_security_group.worker_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
