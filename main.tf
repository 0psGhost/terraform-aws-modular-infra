locals {
  name_prefix = "${var.environment}-${var.project_name}"
}

module "vpc" {
  source = "./modules/vpc"

  vpc_name             = "${local.name_prefix}-vpc"
  vpc_cidr             = var.vpc_cidr
  azs                  = var.azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

module "iam" {
  source = "./modules/iam"

  role_name   = "${local.name_prefix}-ec2-role"
  policy_arns = var.iam_policy_arns
}

module "alb_sg" {
  source = "./modules/sg"

  sg_name       = "${local.name_prefix}-alb-sg"
  vpc_id        = module.vpc.vpc_id
  ingress_rules = var.alb_ingress_rules
}

module "ec2_sg" {
  source = "./modules/sg"

  sg_name       = "${local.name_prefix}-ec2-sg"
  vpc_id        = module.vpc.vpc_id
  ingress_rules = var.ec2_ingress_rules
}

module "rds_sg" {
  source = "./modules/sg"

  sg_name       = "${local.name_prefix}-rds-sg"
  vpc_id        = module.vpc.vpc_id
  ingress_rules = var.rds_ingress_rules
}

module "ec2" {
  source = "./modules/ec2"

  instance_count       = var.ec2_instance_count
  instance_type        = var.ec2_instance_type
  name_prefix          = "${local.name_prefix}-web"
  subnet_ids           = module.vpc.public_subnet_ids
  security_group_ids   = [module.ec2_sg.sg_id]
  key_name             = var.ec2_key_name
  public_key_path      = var.public_key_path
  iam_instance_profile = module.iam.instance_profile_name
  environment          = var.environment
  user_data            = var.user_data
}

module "alb" {
  source = "./modules/alb"

  alb_name            = "${local.name_prefix}-alb"
  vpc_id              = module.vpc.vpc_id
  subnet_ids          = module.vpc.public_subnet_ids
  security_group_ids  = [module.alb_sg.sg_id]
  target_instance_ids = module.ec2.instance_ids
  target_port         = var.alb_target_port
}

module "rds" {
  source = "./modules/rds"

  name_prefix        = local.name_prefix
  environment        = var.environment
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_ids = [module.rds_sg.sg_id]
  db_name            = var.db_name
  db_username        = var.db_username
  db_password        = var.db_password
}