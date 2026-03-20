#!/usr/bin/env bash
set -euo pipefail

APP_DIR="${APP_DIR:-/app}"
ARTIFACT="${APP_DIR}/artifact/service.tar.gz"
CHECKSUM_FILE="${APP_DIR}/artifact/service.tar.gz.sha256"
SIMULATE_TRANSFER_GLITCH="${SIMULATE_TRANSFER_GLITCH:-0}"

if [[ ! -f "${ARTIFACT}" || ! -f "${CHECKSUM_FILE}" ]]; then
  echo "[deploy] missing artifact or checksum"
  exit 1
fi

if [[ "${SIMULATE_TRANSFER_GLITCH}" == "1" ]]; then
  cp "${ARTIFACT}" "${ARTIFACT}.corrupt"
  truncate -s -128 "${ARTIFACT}.corrupt"
  ARTIFACT="${ARTIFACT}.corrupt"
fi

computed="$(sha256sum "${ARTIFACT}" | awk '{print $1}')"
expected="$(tr -d ' \n\r' < "${CHECKSUM_FILE}")"

if [[ "${computed}" != "${expected}" ]]; then
  echo "[deploy] artifact integrity check failed"
  echo "[deploy] expected=${expected}"
  echo "[deploy] computed=${computed}"
  exit 1
fi

python3 -m py_compile "${APP_DIR}/microservice.py"
python3 "${APP_DIR}/microservice.py" > "${APP_DIR}/artifact/deploy_result.json"
echo "[deploy] deployment successful"
