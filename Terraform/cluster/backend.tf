terraform {
  backend "s3" {
    key     = "eks-cluster-infra/terraform.tfstate"
    encrypt = true
  }
}
