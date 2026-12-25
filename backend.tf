terraform {
  backend "s3" {
    bucket       = "<your-terraform-state-bucket>"
    key          = "infra_state.key"
    use_lockfile = true
    region       = "us-east-1"
  }
}