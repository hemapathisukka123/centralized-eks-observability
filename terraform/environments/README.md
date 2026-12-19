# Terraform environments

This project targets the new AWS account `739313556325` and Mumbai region
`ap-south-1` only. Each root uses the EC2 instance profile credentials and has
`allowed_account_ids` configured as an account safety guard.

```text
terraform/
├── environments/
│   ├── application/          # Mumbai application VPC, EKS and ECR
│   ├── elk/mumbai/            # Dedicated Mumbai observability VPC and EKS
│   └── connectivity/mumbai/   # VPC peering, private routes and OTLP ingress
└── modules/                   # Shared reusable Terraform modules
```

## Important: clean state

The previous archive contained `.terraform` working directories, local state
files, state backups and saved plans from an earlier environment/account. Those
generated files have been removed from this refreshed Terraform package. Each
root therefore starts with a new local state. Do not apply it against resources
that already exist without reviewing/importing them first.

The default VPC in the new AWS account is not managed or modified by these roots.
The application and observability stacks each create their own custom VPC.

## Deployment order

1. `environments/application` — deploy Mumbai application VPC, EKS and ECR.
2. `environments/elk/mumbai` — deploy dedicated observability VPC and EKS.
3. `environments/connectivity/mumbai` — create VPC peering, private routes and
   allow the existing OTel gateway NodePorts from the application VPC.

The connectivity root requires both EKS clusters and both VPCs to exist.

## Before applying

- Copy each `terraform.tfvars.example` to `terraform.tfvars`.
- Set `admin_public_cidr` to the public egress IP of the RHEL server/admin host
  in `/32` format.
- Confirm EKS Kubernetes version availability/support in `ap-south-1`.
- Review instance sizes, desired node counts, EBS storage, NAT Gateway charges,
  load balancers, and the monthly budget before applying.
- The application default is three nodes total; the observability default is
  three nodes total. These are not three nodes per AZ.
- The previous design input of 37 GB/day raw ingest and 30-day retention needs
  a separate Elasticsearch capacity calculation before production deployment.
- The VPC module creates one NAT Gateway per VPC to reduce cost. Private subnets
  in all three AZs share that NAT Gateway, which is not AZ-resilient.
- Elasticsearch and Kibana must not be exposed publicly as a workaround for
  missing private connectivity.

## State management

The roots currently use local Terraform state on the RHEL EC2 host. Keep the
state files private and back them up securely. For team or production use,
configure a secured S3 backend and state locking before applying.
