# Mumbai VPC connectivity

Run this root only after both the application and observability roots have been
successfully applied.

It:
- Looks up the two VPCs and EKS clusters by their Terraform-created names.
- Creates same-account, same-region VPC peering.
- Adds private route-table routes in both VPCs.
- Allows OTLP NodePort TCP 30417 and 30418 from the application VPC to the
  observability EKS cluster security group.

The OTLP rules match the existing Kubernetes gateway NodePorts in this project.
If those service NodePorts change, update this root accordingly.

## Run

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=connectivity.tfplan
terraform apply connectivity.tfplan
```

This does not expose Elasticsearch or Kibana publicly. Keep those services private
and expose Kibana only through the access method you choose separately.
