#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
username=${1:-}
email=${2:-}
if [ -z "$username" ]; then printf 'Citizens administrator username: '; read -r username; fi
if [ -z "$email" ]; then printf 'Email: '; read -r email; fi
docker compose exec citizens python -m citizens.standalone create-admin --username "$username" --email "$email"
