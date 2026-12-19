# Mumbai application EKS

This root module deploys only the Mumbai application environment in AWS account
`739313556325` and region `ap-south-1`.

It creates:
- A dedicated application VPC (`10.20.0.0/16`) with public/private subnets in three Mumbai AZs.
- EKS control-plane and worker IAM roles.
- The application EKS cluster `obs-dev-mumbai-app`.
- One managed node group spanning the three private subnets.
- The central application ECR repository in Mumbai.

The AWS provider has `allowed_account_ids` set to the new account as a safety check.
It uses the EC2 instance profile credentials automatically; do not add static access
keys or an AWS profile to this configuration.

## Configure inputs

```bash
cp terraform.tfvars.example terraform.tfvars
```

Set `admin_public_cidr` to the public egress IP of the machine that will access the
Kubernetes API, in `/32` format. To check the RHEL server's public egress IP:

```bash
curl -s https://checkip.amazonaws.com
```

Confirm that EKS Kubernetes version `1.33` is still supported in Mumbai before
applying. Change `kubernetes_version` if required.

## Run

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=app.tfplan
terraform apply app.tfplan
```

This root has a new, clean local state. Review the plan carefully before applying.
The default `desired_nodes = 3` means three nodes total, not three nodes per AZ.

The VPC connectivity to the observability VPC is created separately by
`terraform/environments/connectivity/mumbai` after both EKS environments exist.
