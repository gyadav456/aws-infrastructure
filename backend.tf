terraform {
  # backend "s3" {
  #   bucket         = "terraform-state-REPLACEME"
  #   key            = "global/s3/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-locks"
  #   encrypt        = true
  # }
  backend "local" {
    path = "terraform.tfstate"
  }
}
