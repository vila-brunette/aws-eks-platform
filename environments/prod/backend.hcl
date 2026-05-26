# backend.hcl — referenced by: terraform init -backend-config=backend.hcl
# S3 bucket and DynamoDB table must be created before first init (see bootstrap.sh)

bucket         = "platform-terraform-state-prod"
key            = "prod/eks/terraform.tfstate"
region         = "us-east-1"
encrypt        = true
dynamodb_table = "platform-terraform-locks"
