output "instance_profile_name" {
  value       = aws_iam_instance_profile.this.name
  description = "Name of the IAM instance profile for EC2"
}
