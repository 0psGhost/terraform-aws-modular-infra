variable "role_name" {
  type        = string
  description = "Name of the IAM role and instance profile"
}

variable "policy_arns" {
  type        = list(string)
  description = "List of IAM policy ARNs to attach to the role"
  default     = ["arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"]
}
