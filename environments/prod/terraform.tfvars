# Production environment — review all values before apply

environment     = "prod"
cluster_name    = "platform-prod"
cluster_version = "1.29"
aws_region      = "us-east-1"

vpc_cidr = "10.0.0.0/16"

# m5.xlarge: 4 vCPU / 16GB — sized for microservices density
node_instance_types = ["m5.xlarge"]
node_disk_size      = 50

# Node scaling — adjust based on workload metrics
desired_size = 3
min_size     = 3
max_size     = 10
