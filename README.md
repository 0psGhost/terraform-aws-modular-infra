# Modular Terraform AWS Infrastructure

A reusable, modular Terraform project that provisions a multi-AZ AWS network and compute stack—including a VPC with public and private subnets, custom Security Groups, IAM roles with an Instance Profile, EC2 instances, and an Application Load Balancer (ALB)—using environment-based dynamic naming (`project_name` + `environment`) and native S3 state locking.

---

## Architecture Overview

- **Remote State (`backend.tf`):** Stores Terraform state in an S3 bucket and uses S3 native state locking (`use_lockfile = true`) without requiring a separate DynamoDB table.
- **VPC (`modules/vpc`):** Provisions a custom VPC, Internet Gateway, route tables, and configurable lists of public and private subnets distributed across multiple Availability Zones.
- **Security Groups (`modules/sg`):** Creates dynamic, rule-driven Security Groups for the ALB (public HTTP) and EC2 instances (SSH + internal ALB traffic).
- **IAM (`modules/iam`):** Creates an EC2 IAM Role, attaches managed policies (e.g., SSM and S3 access), and wraps it in an Instance Profile.
- **EC2 (`modules/ec2`):** Launches a configurable count of Ubuntu 24.04 LTS instances across subnets using a dynamic `aws_ami` lookup, SSH key pair, Security Group, and IAM Instance Profile.
- **ALB (`modules/alb`):** Deploys an internet-facing Application Load Balancer, HTTP Listener, Target Group, and registers all EC2 instances as targets.

---

## Project Structure

```text
.
├── backend.tf              # Remote S3 backend configuration with S3 lockfile
├── main.tf                 # Root module orchestration and dynamic locals
├── variables.tf            # Root input variable declarations
├── dev.tfvars              # Environment-specific values (e.g., dev, prod)
├── .gitignore              # Excludes local state, cache, and private keys
└── modules/
    ├── vpc/                # VPC, Subnets, IGW, and Route Tables
    ├── sg/                 # Dynamic Security Group module
    ├── iam/                # EC2 IAM Role and Instance Profile
    ├── ec2/                # EC2 instances, AMI data lookup, and Key Pair
    └── alb/                # Application Load Balancer, Listener, and Target Group
```

---

## Prerequisites

1. **Terraform** (`>= 1.10.0`) — Required for native S3 state locking via `use_lockfile = true`.
2. **AWS CLI** configured with valid credentials (`aws configure`).
3. **An existing S3 Bucket** for storing remote state and `.tflock` files.
4. **An SSH Key Pair** (`infra` and `infra.pub`) generated in the root project directory.

---

## Remote State & S3 Native Locking

Instead of provisioning a separate DynamoDB table for state locking, this project uses Terraform's built-in S3 lockfile mechanism (`use_lockfile = true`). When `terraform plan` or `terraform apply` runs, Terraform automatically creates a temporary `.tflock` file directly inside the S3 bucket alongside `infra_state.key` and removes it once the operation completes.

```hcl
terraform {
  backend "s3" {
    bucket       = "<your-terraform-state-bucket>"
    key          = "infra_state.key"
    use_lockfile = true
    region       = "<your-aws-region>"
  }
}
```

> **Note:** Ensure your IAM user/role has `s3:GetObject`, `s3:PutObject`, `s3:DeleteObject`, and `s3:ListBucket` permissions on the state bucket so Terraform can manage both the state file and the lock file.

---

## Generating the SSH Key Pair

Before running Terraform, generate an SSH key pair in the root directory so the EC2 module can upload `infra.pub` to AWS.

### Option 1: Ed25519 (Recommended)
Run this in PowerShell, Command Prompt, or Bash from the project root:

```bash
ssh-keygen -t ed25519 -f ./infra -N ""
```

### Option 2: RSA 4096-bit
If you prefer RSA keys:

```bash
ssh-keygen -t rsa -b 4096 -f ./infra -N ""
```

This creates two files in your root directory:
- `infra` — Your **private key** (keep this secret; already excluded in `.gitignore`).
- `infra.pub` — Your **public key** (referenced by `public_key_path = "infra.pub"` in `dev.tfvars`).

---

## Usage

### 1. Clone the Repository
```bash
git clone https://github.com<your-username>/terraform-aws-modular-infrastructure.git
cd terraform-aws-modular-infrastructure
```

### 2. Configure Environment Variables
Update `dev.tfvars` (or create a `prod.tfvars`) to customize your environment, CIDRs, instance count, or security group ports:

```hcl
aws_region   = "ap-south-1"
project_name = "myapp"
environment  = "dev"

vpc_cidr             = "10.0.0.0/16"
azs                  = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
private_subnet_cidrs = ["10.0.101.0/24", "10.0.102.0/24"]

ec2_instance_count = 3
ec2_instance_type  = "t3.micro"
ec2_key_name       = "infra"
public_key_path    = "infra.pub"

alb_target_port = 80
```

### 3. Initialize, Plan, and Apply
```bash
# Initialize the S3 backend, providers, and local child modules
terraform init

# Preview infrastructure changes (acquires S3 lockfile automatically)
terraform plan -var-file="dev.tfvars"

# Provision the infrastructure
terraform apply -var-file="dev.tfvars"
```

### 4. Connect via SSH
Once provisioned, connect to any EC2 instance using its public IP and your private key:

```bash
ssh -i ./infra ec2-user@<EC2_PUBLIC_IP>
```

### 5. Clean Up Resources
To avoid ongoing AWS charges, destroy the stack when finished:

```bash
terraform destroy -var-file="dev.tfvars"
```

---

## Outputs

| Name | Description |
| :--- | :--- |
| `alb_url` | HTTP URL of the provisioned Application Load Balancer |
