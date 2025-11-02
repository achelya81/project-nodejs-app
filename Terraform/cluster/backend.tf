terraform {
  backend "s3" {
    key     = "cluster/terraform.tfstate"
    encrypt = true
  }
}
