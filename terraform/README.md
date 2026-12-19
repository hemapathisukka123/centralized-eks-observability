# Terraform deployment guide

Target account: `739313556325`
Target region: `ap-south-1` (Mumbai)

The Terraform directory has been refreshed for a new, Mumbai-only deployment.
It intentionally contains no previous `.terraform` directories, state files,
state backups or saved plan files.

See `environments/README.md` for deployment order and prerequisites.

Use the EC2 instance profile role `TerraformExecutionRole`; the AWS provider
does not require static access keys or an AWS CLI profile.
