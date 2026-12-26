project_name = "myapp"
environment  = "dev"

# VPC Settings
vpc_cidr             = "10.0.0.0/16"
azs                  = ["us-east-1a", "us-east-1b", "us-east-1c"]
public_subnet_cidrs  = ["10.0.0.0/24", "10.0.2.0/24", "10.0.4.0/24"]
private_subnet_cidrs = ["10.0.1.0/24", "10.0.3.0/24", "10.0.5.0/24"]

# IAM Settings
iam_policy_arns = [
  "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
  "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
]

# Security Group Rules
alb_ingress_rules = [
  {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTP from internet"
  }
]

ec2_ingress_rules = [
  {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH access"
  },
  {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    description = "Allow HTTP from VPC/ALB"
  }
]

rds_ingress_rules = [
  {
    from_port       = 3306 # Use 5432 for PostgreSQL
    to_port         = 3306
    protocol        = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    description = "Allow HTTP from VPC/ALB"
  }
]

# EC2 Settings
ec2_instance_count = 1
ec2_instance_type  = "t3.micro"
ec2_key_name       = "infra"
public_key_path    = "infra.pub"
user_data          = "script.sh"

# ALB Settings
alb_target_port = 80

# RDS Configuration
db_name              = "appdb"
db_username          = "admin"
db_password          = "adminpassword"       # never use this in production
db_engine            = "mysql"       # Optional if using module defaults
db_engine_version    = "8.0"         # Optional if using module defaults
db_instance_class    = "db.t3.micro" # Free-tier eligible
db_allocated_storage = 20