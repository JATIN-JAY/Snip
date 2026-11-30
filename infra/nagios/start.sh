#!/usr/bin/env bash
set -euo pipefail

nagios_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd -- "${nagios_dir}/../.." && pwd)"
terraform_dir="${repo_root}/infra/terraform"

if [[ ! -f "${nagios_dir}/.env" ]]; then
  echo "Create infra/nagios/.env and set NAGIOSADMIN_PASS before starting Nagios." >&2
  exit 2
fi

target_host="$(terraform -chdir="${terraform_dir}" output -raw public_ip)"
mkdir -p "${nagios_dir}/generated"
sed "s/__SNIP_TARGET_HOST__/${target_host}/g" \
  "${nagios_dir}/snipops.cfg.tmpl" > "${nagios_dir}/generated/snipops.cfg"

docker compose \
  --project-directory "${nagios_dir}" \
  --env-file "${nagios_dir}/.env" \
  -f "${nagios_dir}/docker-compose.yml" \
  up -d

printf 'Nagios is starting at http://localhost:8080 (login: nagiosadmin).\n'
