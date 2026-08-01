terraform {
  backend "s3" {
    bucket       = "iac0reigns0supreme-terraform-state-bucket-kasir-barati"
    key          = "dockerized-reactjs/terraform.tfstate"
    region       = "eu-central-1"
    encrypt      = true
    use_lockfile = true
  }
}
