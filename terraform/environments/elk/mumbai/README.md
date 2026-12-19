# Mumbai observability EKS

This root module deploys the centralized observability environment in AWS account
`739313556325`, region `ap-south-1`.

It creates:
- A dedicated observability VPC (`10.40.0.0/16`) with public/private subnets in three AZs.
- EKS control-plane and worker IAM roles.
- EKS cluster `obs-dev-mumbai-observability`.
- An observability managed node group.
- The EBS CSI add-on and its IRSA role.
- A private, versioned S3 bucket for Elasticsearch snapshots.
- The AWS Load Balancer Controller IAM policy attachment.
- An optional monthly AWS Budget alert.

The AWS provider uses the EC2 instance profile and restricts deployment to account
`739313556325`. Do not add permanent AWS access keys.

## Configure inputs

```bash
cp terraform.tfvars.example terraform.tfvars
```

Set `admin_public_cidr` to the public egress IP of the machine that will access the
Kubernetes API, in `/32` format. Check the RHEL server's public egress IP with:

```bash
curl -s https://checkip.amazonaws.com
```

Confirm that EKS Kubernetes version `1.33` is still supported in Mumbai before
applying. Change it if necessary.

## Run

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=observability.tfplan
terraform apply observability.tfplan
```

The default `observability_desired_nodes = 3` means three nodes total, not three
nodes per AZ. The previous project sizing reference of 37 GB/day ingestion and
30-day retention must be capacity-validated before production use; these defaults
are a starting point, not a validated production Elasticsearch sizing.

VPC connectivity to the application VPC is created separately by
`terraform/environments/connectivity/mumbai` after both EKS environments exist.
