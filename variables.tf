variable "project_name" {
  type        = string
  description = "Project name used as the base prefix for all resources"
}

variable "environment" {
  type        = string
  description = "Deployment environment (e.g., dev, staging, prod)"
}

# --- VPC Variables ---
variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
}

variable "azs" {
  type        = list(string)
  description = "List of Availability Zones"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "List of CIDR blocks for public subnets"
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "List of CIDR blocks for private subnets"
  default     = []
}

# --- IAM Variables ---
variable "iam_policy_arns" {
  type        = list(string)
  description = "List of IAM policy ARNs to attach"
  default     = ["arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"]
}

# --- Security Group Variables ---
variable "alb_ingress_rules" {
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
    description = optional(string, "")
  }))
  description = "Ingress rules for the ALB security group"
}

variable "ec2_ingress_rules" {
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
    description = optional(string, "")
  }))
  description = "Ingress rules for the EC2 security group"
}

variable "rds_ingress_rules" {
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
    description = optional(string, "")
  }))
  description = "Ingress rules for the RDS security group"
}

# --- EC2 Variables ---
variable "ec2_instance_count" {
  type        = number
  description = "Number of EC2 instances to create"
}

variable "ec2_instance_type" {
  type        = string
  description = "EC2 instance type"
}

variable "ec2_key_name" {
  type        = string
  description = "Existing AWS key pair name for SSH"
}

variable "public_key_path" {
  type        = string
  description = "Path to the local SSH public key file"
  default     = "~/.ssh/id_ed25519.pub"
}

variable "user_data" {
  type        = string
  description = "bootstrap script to install during startup"
}

# --- ALB Variables ---

variable "alb_target_port" {
  type        = number
  description = "Port on EC2 instances receiving ALB traffic"
  default     = 80
}

# --- RDS Variables ---

variable "db_name" {
  type = string
}

variable "db_username" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "db_allocated_storage" {
  type    = number
  default = 20
}

variable "db_engine" {
  type    = string
  default = "mysql" # or "postgres"
}

variable "db_engine_version" {
  type    = string
  default = "8.0"
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}