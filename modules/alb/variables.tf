variable "alb_name" {
  type        = string
  description = "Name of the Application Load Balancer"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID for the Target Group"
}

variable "subnet_ids" {
  type        = list(string)
  description = "Public subnet IDs across at least 2 AZs for the ALB"
}

variable "security_group_ids" {
  type        = list(string)
  description = "Security group IDs to attach to the ALB"
}

variable "target_instance_ids" {
  type        = list(string)
  description = "List of EC2 instance IDs to register in the Target Group"
}

variable "target_port" {
  type        = number
  description = "Port on which EC2 instances receive traffic"
  default     = 80
}
