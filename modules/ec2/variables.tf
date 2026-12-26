variable "instance_count" {
  type        = number
  description = "Number of EC2 instances to launch"
  default     = 1
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t3.micro"
}

variable "subnet_ids" {
  type        = list(string)
  description = "List of subnet IDs to distribute instances across"
}

variable "security_group_ids" {
  type        = list(string)
  description = "List of security group IDs to attach"
  default     = []
}

variable "name_prefix" {
  type        = string
  description = "Name prefix for EC2 instances"
  default     = "app-server"
}

variable "key_name" {
  type        = string
  description = "Name to assign to the AWS Key Pair"
}

variable "public_key_path" {
  type        = string
  description = "Path to the local SSH public key file"
}

variable "iam_instance_profile" {
  type        = string
  description = "IAM instance profile name to attach to EC2 instances"
  default     = null
}

variable "environment" {
  type        = string
  description = "environment name. Eg: dev, stg, prod"
}

variable "user_data" {
  type        = string
  description = "bootstrap script to install during startup"
}