#!/bin/bash
# Sends Alertmanager's emails to whoever pushed the commit being deployed.
# Usage: set-alert-receiver.sh <email of the commit's author>
set -euo pipefail
CONFIG=${CONFIG:-/opt/monitoring/alertmanager.yml}
FALLBACK=qasimalik@gmail.com   # used when the commit has no address that can receive email

EMAIL=${1:-}
if ! [[ $EMAIL =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$ ]] ||
   [[ ${EMAIL,,} =~ (noreply|@example\.|\.local$|\.localdomain$|\.internal$) ]]; then
    echo "'$EMAIL' cannot receive email, using $FALLBACK"
    EMAIL=$FALLBACK
fi

OLD=$(cat "$CONFIG")
NEW=$(printf '%s\n' "$OLD" | sed -E "s/^( *- to: ).*/\1$EMAIL/")
# Write in place: the container has this exact file mounted
printf '%s\n' "$NEW" > "$CONFIG"
if ! docker exec alertmanager amtool check-config /etc/alertmanager/alertmanager.yml >/dev/null; then
    printf '%s\n' "$OLD" > "$CONFIG"
    echo "The new configuration is invalid, so the old one was restored"
    exit 1
fi
docker kill --signal=HUP alertmanager >/dev/null
echo "Alert emails now go to $EMAIL"
