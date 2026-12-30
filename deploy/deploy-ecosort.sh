#!/bin/bash
set -euo pipefail

VERSION="${1:?Usage: deploy-ecosort.sh VERSION}"

BASE="/var/www/ecosort"
RELEASE="$BASE/releases/$VERSION"

echo "Starting EcoSort deployment: $VERSION"

if [ ! -d "$RELEASE" ]; then
    echo "ERROR: Release directory not found."
    exit 1
fi

if [ ! -f "$RELEASE/health.json" ] || [ ! -f "$RELEASE/version.json" ]; then
    echo "ERROR: Required files missing."
    exit 1
fi

OLD_TARGET=$(readlink -f "$BASE/current")

ln -sfn "$RELEASE" "$BASE/current"

if nginx -t; then
    systemctl reload nginx
else
    ln -sfn "$OLD_TARGET" "$BASE/current"
    echo "Nginx validation failed. Rollback completed."
    exit 1
fi

ACTUAL_VERSION=$(curl --fail --silent http://127.0.0.1/version.json |
    python3 -c 'import json,sys; print(json.load(sys.stdin).get("version",""))')

if [ "$ACTUAL_VERSION" = "$VERSION" ] &&
   curl --fail --silent http://127.0.0.1/health.json > /dev/null; then
    echo "EcoSort $VERSION deployed successfully."
else
    ln -sfn "$OLD_TARGET" "$BASE/current"
    systemctl reload nginx
    echo "Verification failed. Rollback completed."
    exit 1
fi
