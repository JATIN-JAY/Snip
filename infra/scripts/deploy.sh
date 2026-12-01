#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd -- "${script_dir}/../.." && pwd)"
terraform_dir="${repo_root}/infra/terraform"
ansible_dir="${repo_root}/infra/ansible"
export ANSIBLE_CONFIG="${ansible_dir}/ansible.cfg"

for command in terraform ansible-playbook; do
  if ! command -v "${command}" >/dev/null 2>&1; then
    echo "Required command '${command}' was not found. Install it in this WSL/Linux environment first." >&2
    exit 2
  fi
done

if [[ -z "${SNIP_SSH_PRIVATE_KEY:-}" ]]; then
  echo "Set SNIP_SSH_PRIVATE_KEY to the path of the private key matching public_key_path." >&2
  exit 2
fi

if [[ ! -f "${SNIP_SSH_PRIVATE_KEY}" ]]; then
  echo "SSH private key not found: ${SNIP_SSH_PRIVATE_KEY}" >&2
  exit 2
fi

if [[ ! -f "${ansible_dir}/group_vars/all/vault.yml" ]]; then
  echo "Create infra/ansible/group_vars/all/vault.yml with ansible-vault before deploying." >&2
  exit 2
fi

if ! grep -q '^\$ANSIBLE_VAULT;' "${ansible_dir}/group_vars/all/vault.yml"; then
  echo "The Ansible vault file is not encrypted. Run ansible-vault encrypt on vault.yml." >&2
  exit 2
fi

public_ip="$(terraform -chdir="${terraform_dir}" output -raw public_ip)"
if [[ -z "${public_ip}" ]]; then
  echo "Terraform did not return a public IP. Apply the reviewed Terraform plan first." >&2
  exit 2
fi

ansible-playbook \
  -i "${public_ip}," \
  -u ubuntu \
  --private-key "${SNIP_SSH_PRIVATE_KEY}" \
  "${ansible_dir}/playbook.yml" \
  --ask-vault-pass \
  "$@"
