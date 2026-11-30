# SnipOps

SnipOps adds repeatable infrastructure, deployment, and monitoring around the existing Snip app.

## Components

- Terraform provisions one Ubuntu EC2 instance and a security group in the default VPC.
- Ansible installs Docker, writes the production environment file from Ansible Vault, and deploys the two Snip services with Docker Compose.
- A local Nagios Core container checks SSH reachability, the frontend on port 80, and API on port 3000.
- MongoDB remains an externally hosted MongoDB-compatible service; this deployment does not start a database container.

## Local Docker demo

Run Snip with the root Compose file first. To monitor that local stack without creating AWS resources:

1. Copy `infra/nagios/.env.example` to `infra/nagios/.env` and replace the sample Nagios password with a private password.
2. From the repository root, run `docker compose --project-directory infra/nagios --env-file infra/nagios/.env -f infra/nagios/docker-compose.local.yml up -d`.
3. Open `http://localhost:8081` and sign in as `nagiosadmin` with the password from `.env`.

The local checks probe the frontend on port 80, backend API on port 3000, and MongoDB on port 27017 through Docker Desktop's host gateway. The compose file mounts these checks as Nagios's included `localhost.cfg`. This local monitoring setup is separate from the Terraform-backed Nagios launcher described below.

AWS is the initial Terraform provider because the project report specifically calls for EC2. The Ansible role and Compose stack are not tied to AWS. The AWS resources are not created by these files until you run `terraform apply`.

## Cost and access

The Terraform security group restricts SSH to the CIDR you provide and exposes only ports 80 and 3000 publicly. Use an AWS account plan or credits that cover the selected resources, inspect `terraform plan`, and destroy the instance when the demonstration is finished. A local Linux VM can be used for Ansible and Nagios practice without cloud compute charges.

## Local prerequisites

- Terraform CLI and AWS CLI credentials for the AWS path
- Ansible on a Linux control environment (WSL2 is suitable on Windows)
- Docker Engine with the Compose plugin on the target Linux host
- Ansible's `community.docker` collection

Install the collection from the control environment:

```sh
ansible-galaxy collection install -r infra/ansible/requirements.yml
```

## First deployment

1. Copy `infra/terraform/terraform.tfvars.example` to `infra/terraform/terraform.tfvars`, then set your SSH CIDR and public key path.
2. Run `terraform init`, `terraform plan`, then `terraform apply` from `infra/terraform`.
3. Create `infra/ansible/group_vars/all/vault.yml` with `ansible-vault create` and set `vault_mongodb_uri` and `vault_jwt_secret`.
4. From WSL2 or another Linux control host, run `bash infra/scripts/deploy.sh` with `SNIP_SSH_PRIVATE_KEY` set to the matching private key and enter the Ansible Vault password when prompted.
5. Create `infra/nagios/.env` with a private `NAGIOSADMIN_PASS`, then run `bash infra/nagios/start.sh` from WSL2 with Docker available. It reads the target IP from Terraform and opens the dashboard at `http://localhost:8080`.

The deployment script reads the server address from Terraform output and passes it to Ansible as a one-host inventory. It never applies Terraform automatically.

## Teardown

Run `terraform destroy` from `infra/terraform` after the demo. Keep the local Terraform state until destroy completes; state files are ignored by Git because they may contain infrastructure details and sensitive values.
