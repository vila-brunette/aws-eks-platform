environment     = "dev"
cluster_name    = "platform-dev"
cluster_version = "1.29"
aws_region      = "us-east-1"

vpc_cidr = "10.1.0.0/16"

# t3.medium is sufficient for dev workloads
node_instance_types = ["t3.medium"]
node_disk_size      = 20

desired_size = 2
min_size     = 1
max_size     = 3

# Replace with your team's IP ranges
developer_cidrs = ["0.0.0.0/0"]
