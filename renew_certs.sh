#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOMAIN_FILE="$SCRIPT_DIR/.acme_domain"
LOG_FILE="$SCRIPT_DIR/.acme_renew.log"
ACME="$HOME/.acme.sh/acme.sh"

if [ ! -f "$ACME" ] && command -v acme.sh >/dev/null 2>&1; then
    ACME="$(command -v acme.sh)"
fi

DOMAIN=$(cat "$DOMAIN_FILE" 2>/dev/null || true)
if [ -z "$DOMAIN" ]; then
    echo "$(date): No domain found in $DOMAIN_FILE" >> "$LOG_FILE"
    exit 1
fi

echo "$(date): Starting renewal for $DOMAIN" >> "$LOG_FILE"

docker compose -f "$SCRIPT_DIR/docker-compose.yml" stop xray-nginx >> "$LOG_FILE" 2>&1 || true

if "$ACME" --renew -d "$DOMAIN" --force >> "$LOG_FILE" 2>&1; then
    echo "$(date): Renewal successful" >> "$LOG_FILE"
else
    echo "$(date): Renewal failed" >> "$LOG_FILE"
fi

docker compose -f "$SCRIPT_DIR/docker-compose.yml" start xray-nginx >> "$LOG_FILE" 2>&1 || true
