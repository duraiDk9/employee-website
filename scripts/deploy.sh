#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo "Usage: $0 ubuntu@PUBLIC_IP [SSH_KEY_PATH]" >&2
  exit 2
fi

host=$1
key=${2:-}
ssh_args=(-o StrictHostKeyChecking=accept-new)
if [[ -n "$key" ]]; then ssh_args+=(-i "$key"); fi

jar="target/employee-portal.jar"
if [[ ! -f "$jar" ]]; then
  echo "Build first with: mvn -DskipTests package" >&2
  exit 1
fi

scp "${ssh_args[@]}" "$jar" "$host:/tmp/employee-portal.jar"
ssh "${ssh_args[@]}" "$host" 'sudo install -o www-data -g www-data -m 0640 /tmp/employee-portal.jar /opt/employee-portal/employee-portal.jar && rm /tmp/employee-portal.jar && sudo systemctl restart employee-portal && sudo systemctl --no-pager --full status employee-portal'
