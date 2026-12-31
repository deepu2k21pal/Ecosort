#!/bin/bash
set -euo pipefail

COMMIT="${1:?Usage: azure-vm-deploy.sh COMMIT_SHA}"

if [[ ! "$COMMIT" =~ ^[0-9a-f]{40}$ ]]; then
    echo "ERROR: Invalid commit SHA"
    exit 1
fi

ACCOUNT="ecosortreleases29"
CONTAINER="releases"
CLIENT_ID="cd4e58cc-da49-4bdf-b130-6128897e299f"
BASE="/var/www/ecosort"
WORK="/tmp/ecosort-deploy-$COMMIT"
PREFIX="releases/$COMMIT"
ZIP_NAME="ecosort-${COMMIT:0:7}.zip"

mkdir -p "$WORK"
cd "$WORK"

echo "Downloading release: $COMMIT"

TOKEN=$(curl -fsS -H Metadata:true \
"http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fstorage.azure.com%2F&client_id=$CLIENT_ID" \
| python3 -c 'import json,sys; print(json.load(sys.stdin)["access_token"])')

for FILE in "$ZIP_NAME" SHA256SUMS.txt; do
    curl -fsS \
      -H "Authorization: Bearer $TOKEN" \
      -H "x-ms-version: 2023-11-03" \
      "https://$ACCOUNT.blob.core.windows.net/$CONTAINER/$PREFIX/$FILE" \
      -o "$FILE"
done

sha256sum -c SHA256SUMS.txt

VERSION=$(python3 -c '
import json,zipfile
with zipfile.ZipFile("'$ZIP_NAME'") as z:
    d=json.loads(z.read("version.json"))
    assert d["commit"] == "'$COMMIT'"
    print(d["version"])
')

RELEASE="$BASE/releases/$VERSION-$COMMIT"
mkdir -p "$RELEASE"
unzip -oq "$ZIP_NAME" -d "$RELEASE"

find "$RELEASE" -type d -exec chmod 755 {} \;
find "$RELEASE" -type f -exec chmod 644 {} \;

test -f "$RELEASE/health.json"
test -f "$RELEASE/version.json"

OLD_TARGET=$(readlink -f "$BASE/current")
test -d "$OLD_TARGET"

ln -sfn "$RELEASE" "$BASE/current"

if ! nginx -t || ! systemctl reload nginx; then
    ln -sfn "$OLD_TARGET" "$BASE/current"
    systemctl reload nginx
    echo "Nginx failed. Previous release restored."
    exit 1
fi

if ACTUAL_COMMIT=$(curl -fsS http://127.0.0.1/version.json |
    python3 -c 'import json,sys; print(json.load(sys.stdin)["commit"])') &&
   HEALTH=$(curl -fsS http://127.0.0.1/health.json |
    python3 -c 'import json,sys; print(json.load(sys.stdin)["status"])') &&
   [[ "$ACTUAL_COMMIT" == "$COMMIT" && "$HEALTH" == "ok" ]]; then
    echo "EcoSort deployment successful: $VERSION ($COMMIT)"
else
    ln -sfn "$OLD_TARGET" "$BASE/current"
    systemctl reload nginx
    echo "Verification failed. Previous release restored."
    exit 1
fi
