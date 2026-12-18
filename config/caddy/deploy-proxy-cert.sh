#!/bin/sh
set -eu

IDENTIFIER="${1:?Missing certificate identifier}"
CERT_PATH="${2:?Missing certificate path}"
KEY_PATH="${3:?Missing private key path}"

# Only publish the four proxy wildcards
case "$IDENTIFIER" in
    "*.jjcasa.net"|"*.$NB_PROXY_DOMAIN"|"*.coder.jjcasa.net"|"*.s3.jjcasa.net")
        DOMAIN=${IDENTIFIER#*.}
        ;;
    *) exit 0 ;;
esac

SOURCE="/data/caddy"
DEST="/certs/wildcard"

mkdir -p "$DEST"

# Stage files before replacing the existing certificate
TMP_CERT=$(mktemp "$DEST/.cert.XXXXXX")
TMP_KEY=$(mktemp "$DEST/.key.XXXXXX")

trap 'rm -f "$TMP_CERT" "$TMP_KEY"' EXIT

cp "$SOURCE/$CERT_PATH" "$TMP_CERT"
cp "$SOURCE/$KEY_PATH" "$TMP_KEY"

chmod 0644 "$TMP_CERT"
chmod 0600 "$TMP_KEY"
chown 1000:1000 "$TMP_CERT" "$TMP_KEY"

mv -f "$TMP_KEY" "$DEST/$DOMAIN.key"
mv -f "$TMP_CERT" "$DEST/$DOMAIN.crt"

echo "Deployed wildcard certificate for $IDENTIFIER"