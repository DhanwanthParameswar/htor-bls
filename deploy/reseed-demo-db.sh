#!/usr/bin/env bash
# Resets the demo database to demo/seed.sql snapshot.
set -euo pipefail

DEPLOY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${DEPLOY_DIR}/.." && pwd)"
CREDS="${DEPLOY_DIR}/.credentials"
SEED="${REPO_ROOT}/demo/seed.sql"
DB_NAME="library"
DEMO_USER="demo"
DEMO_PASS="${HTOR_DEMO_PASSWORD:-DemoPass123}"

# Credentials: DB_USER/DB_PASS(/DB_HOST) env (container), else deploy/.credentials (host install).
if [[ -z "${DB_USER:-}" || -z "${DB_PASS:-}" ]] && [[ ! -f "${CREDS}" ]]; then
  echo "Missing ${CREDS} (or DB_USER/DB_PASS env). Run deploy/deploy.sh first." >&2
  exit 1
fi

if [[ ! -f "${SEED}" ]]; then
  echo "Missing ${SEED}" >&2
  exit 1
fi

if [[ -z "${DB_USER:-}" || -z "${DB_PASS:-}" ]]; then
  DB_USER="$(awk -F': ' '/^  user:/{print $2}' "${CREDS}")"
  DB_PASS="$(awk -F': ' '/^  password:/{print $2}' "${CREDS}")"
  DB_HOST="$(awk -F': ' '/^  host:/{print $2}' "${CREDS}")"
fi
DB_HOST="${DB_HOST:-localhost}"

if [[ -z "${DB_USER}" || -z "${DB_PASS}" ]]; then
  echo "Could not parse DB credentials from ${CREDS}" >&2
  exit 1
fi

export MYSQL_PWD="${DB_PASS}"

# Optional: create the tables first (fresh container DB). CREATE DATABASE is skipped because the
# app user only has rights on the existing `library` database.
if [[ "${HTOR_APPLY_SCHEMA:-0}" == "1" ]]; then
  grep -v '^CREATE DATABASE' "${DEPLOY_DIR}/schema.sql" | mysql -h "${DB_HOST}" -u "${DB_USER}" "${DB_NAME}"
fi
DEMO_HASH="$(php -r "echo password_hash('${DEMO_PASS}', PASSWORD_DEFAULT);")"

mysql -h "${DB_HOST}" -u "${DB_USER}" "${DB_NAME}" < "${SEED}"
mysql -h "${DB_HOST}" -u "${DB_USER}" "${DB_NAME}" -e \
  "INSERT INTO users (username, password) VALUES ('${DEMO_USER}', '${DEMO_HASH}');"

unset MYSQL_PWD

COVERS_SRC="${REPO_ROOT}/demo/book-covers"
COVERS_DST="${HTOR_COVERS_DIR:-${REPO_ROOT}/images/books}"
mkdir -p "${COVERS_DST}"
rm -f "${COVERS_DST}"/*.jpeg 2>/dev/null || true
if [[ -d "${COVERS_SRC}" ]]; then
  cp -f "${COVERS_SRC}"/*.jpeg "${COVERS_DST}/" 2>/dev/null || true
fi
chown -R www-data:www-data "${COVERS_DST}" 2>/dev/null || true
chmod 775 "${COVERS_DST}" 2>/dev/null || true

echo "$(date -Iseconds) Demo DB reseeded (${DB_NAME}@${DB_HOST})"
