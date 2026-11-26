variable "vpc_id" {
  type        = string
  description = "The ID of our custom VPC"
}

variable "public_subnet_id" {
  type        = string
  description = "The public subnet ID for the ALB"
}

variable "private_subnet_id" {
  type        = string
  description = "The private subnet ID for the ASG workers"
}

variable "lb_sg_id" {
  type        = string
  description = "Security Group ID for the Load Balancer"
}

variable "worker_sg_id" {
  type        = string
  description = "Security Group ID for the Worker nodes"
}

variable "instance_type" {
  type = string
  description = "Instance type according to AWS available machines"
  default = "t3.medium"
}

variable "placement_group" {
  type = string
}

variable "app_port" {
  type        = number
  description = "The application port exposed by the Java web server container"
  default     = 8000
}

variable "app_version" {
  type = string
}
