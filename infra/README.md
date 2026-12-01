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

Terraform code and the CLI are free, but `terraform apply` creates real AWS resources and AWS account offers, region, and usage determine whether they incur charges. This repository does not apply or destroy resources automatically. If you need a guaranteed no-charge demo, use the local Docker Compose/Nagios path and a disposable Ubuntu VM for Ansible; do not run `terraform apply`.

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

1. Use WSL2 or another Linux control host. Configure AWS credentials outside the repository, then create an SSH key pair with `ssh-keygen -t ed25519 -f ~/.ssh/snipops-demo`.
2. Copy `infra/terraform/terraform.tfvars.example` to `infra/terraform/terraform.tfvars`. Set `ssh_cidr` to your current public IPv4 address with `/32`, and set `public_key_path` to the absolute WSL path of `snipops-demo.pub`.
3. From `infra/terraform`, run `terraform init` and `terraform plan`. Review the plan and your AWS account's current pricing/credits before running `terraform apply`; apply is the only step here that creates billable cloud resources.
4. Create `infra/ansible/group_vars/all/vault.yml` with `ansible-vault create` and set `vault_mongodb_uri` and `vault_jwt_secret`. Use a JWT secret of at least 32 characters.
5. Install the Ansible collection with `ansible-galaxy collection install -r infra/ansible/requirements.yml`.
6. From the repository root in WSL2, set `SNIP_SSH_PRIVATE_KEY` to the matching private key path and run `bash infra/scripts/deploy.sh`. Enter the Ansible Vault password when prompted. The script reads the IP from Terraform state and gives it to the Ansible inventory; it never applies Terraform automatically.
7. Create `infra/nagios/.env` with a private `NAGIOSADMIN_PASS`, then run `bash infra/nagios/start.sh` from WSL2 with Docker available. It reads the same target IP and opens Nagios at `http://localhost:8080`.

The deployment script reads the server address from Terraform output and passes it to Ansible as a one-host inventory. It never applies Terraform automatically.

## Teardown

Run `terraform destroy` from `infra/terraform` after the demo. Keep the local Terraform state until destroy completes; state files are ignored by Git because they may contain infrastructure details and sensitive values.
