terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }

  backend "s3" {
    # Populated by backend.hcl — do not hardcode here
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

locals {
  common_tags = {
    Environment = var.environment
    Project     = var.cluster_name
    ManagedBy   = "terraform"
    Repo        = "aws-eks-platform"
  }
}

################################################################################
# VPC
################################################################################

module "vpc" {
  source = "../../modules/vpc"

  cluster_name            = var.cluster_name
  vpc_cidr                = var.vpc_cidr
  az_count                = 2
  flow_log_retention_days = 90

  tags = local.common_tags
}

################################################################################
# IAM
################################################################################

module "iam" {
  source = "../../modules/iam"

  cluster_name      = var.cluster_name
  oidc_provider_arn = module.eks.oidc_provider_arn
  oidc_provider_url = trimprefix(module.eks.oidc_provider_url, "https://")

  tags = local.common_tags

  depends_on = [module.eks]
}

################################################################################
# EKS
################################################################################

module "eks" {
  source = "../../modules/eks"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  cluster_role_arn = module.iam.cluster_role_arn
  node_role_arn    = module.iam.node_role_arn
  ebs_csi_role_arn = module.iam.ebs_csi_role_arn

  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids

  node_instance_types    = var.node_instance_types
  node_disk_size         = var.node_disk_size
  desired_size           = var.desired_size
  min_size               = var.min_size
  max_size               = var.max_size
  enable_public_endpoint = false # Private endpoint only in prod
  public_access_cidrs    = []

  tags = local.common_tags
}
