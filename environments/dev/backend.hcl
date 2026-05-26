bucket         = "platform-terraform-state-dev"
key            = "dev/eks/terraform.tfstate"
region         = "us-east-1"
encrypt        = true
dynamodb_table = "platform-terraform-locks"
