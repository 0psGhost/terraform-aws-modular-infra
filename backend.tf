terraform {
  backend "s3" {
    bucket       = "my-practice-tf-state-bucket-836796249453"
    key          = "infra_state.key"
    use_lockfile = true
    region       = "us-east-1"
  }
}