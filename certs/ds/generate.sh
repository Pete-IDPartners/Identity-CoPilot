#!/usr/bin/env bash
#
# Generates a self-signed PEM keypair for ping-ds and distributes it to the
# DS and IDM build contexts. Re-run with --force to rotate.
#
# Usage:
#   ./certs/ds/generate.sh
#   ./certs/ds/generate.sh --force

set -euo pipefail

FORCE=0
for arg in "$@"; do
    case "$arg" in
        -f|--force) FORCE=1 ;;
        -h|--help)
            sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *) echo "unknown arg: $arg" >&2; exit 1 ;;
    esac
done

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/../.." && pwd)"
WORK_DIR="${REPO_ROOT}/certs/ds"
DS_CERT_DIR="${REPO_ROOT}/ds/certs"
IDM_CERT_DIR="${REPO_ROOT}/openidm/certs"

CERT_PEM="${WORK_DIR}/cert.pem"
KEY_PEM="${WORK_DIR}/key.pem"

if [[ -f "$CERT_PEM" && $FORCE -eq 0 ]]; then
    echo "ds cert already exists at $CERT_PEM (use --force to regenerate)"
else
    echo "Generating self-signed cert for CN=ping-ds (SAN: ping-ds, localhost, 127.0.0.1)..."
    mkdir -p "$WORK_DIR"
    # Mount the work dir into a throwaway alpine/openssl container.
    # MSYS/Git Bash on Windows mangles absolute paths in -v args; MSYS_NO_PATHCONV=1 disables that.
    MSYS_NO_PATHCONV=1 docker run --rm -v "${WORK_DIR}:/out" alpine/openssl req \
        -x509 -newkey rsa:2048 -nodes -days 3650 \
        -keyout /out/key.pem -out /out/cert.pem \
        -subj "/CN=ping-ds" \
        -addext "subjectAltName=DNS:ping-ds,DNS:localhost,IP:127.0.0.1" \
        -addext "keyUsage=digitalSignature,keyEncipherment,dataEncipherment,keyCertSign,cRLSign" \
        -addext "extendedKeyUsage=serverAuth,clientAuth"
fi

# Distribute to the DS build context. PingDS PEM key manager wants a single
# file containing cert+key; the trust manager wants the public cert.
mkdir -p "$DS_CERT_DIR"
cat "$CERT_PEM" "$KEY_PEM" > "${DS_CERT_DIR}/ssl-key-pair"
cat "$CERT_PEM" "$KEY_PEM" > "${DS_CERT_DIR}/master-key"
cp -f "$CERT_PEM" "${DS_CERT_DIR}/trust.pem"

# Distribute to the IDM build context (public cert only).
mkdir -p "$IDM_CERT_DIR"
cp -f "$CERT_PEM" "${IDM_CERT_DIR}/ds-ca.pem"

echo "Done. Cert distributed to:"
echo "  $DS_CERT_DIR"
echo "  $IDM_CERT_DIR"
