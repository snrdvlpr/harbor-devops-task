#!/usr/bin/env bash
set -euo pipefail

APP_DIR="${APP_DIR:-/app}"
ARTIFACT_DIR="${APP_DIR}/artifact"
TMP_DIR="${APP_DIR}/.tmp-build"
ENABLE_PARALLEL_COMPRESSION="${ENABLE_PARALLEL_COMPRESSION:-1}"

mkdir -p "${ARTIFACT_DIR}" "${TMP_DIR}"
rm -f "${ARTIFACT_DIR}/service.tar" "${ARTIFACT_DIR}/service.tar.gz" "${ARTIFACT_DIR}/service.tar.gz.sha256"

cp "${APP_DIR}/microservice.py" "${TMP_DIR}/microservice.py"
cp "${APP_DIR}/staging_config.yaml" "${TMP_DIR}/staging_config.yaml"
date -u +"built_at=%Y-%m-%dT%H:%M:%SZ" > "${TMP_DIR}/build_meta.txt"

# Broken behavior:
# - Uses current timestamps in archive members.
# - Writes gzip in background while hashing output immediately (race condition).
tar -cf "${ARTIFACT_DIR}/service.tar" -C "${TMP_DIR}" .

if [[ "${ENABLE_PARALLEL_COMPRESSION}" == "1" ]]; then
  gzip -c "${ARTIFACT_DIR}/service.tar" > "${ARTIFACT_DIR}/service.tar.gz" &
  gzip_pid=$!
  sleep "0.$((RANDOM % 6))"
  sha256sum "${ARTIFACT_DIR}/service.tar.gz" | awk '{print $1}' > "${ARTIFACT_DIR}/service.tar.gz.sha256"
  wait "${gzip_pid}"
else
  gzip -c "${ARTIFACT_DIR}/service.tar" > "${ARTIFACT_DIR}/service.tar.gz"
  sha256sum "${ARTIFACT_DIR}/service.tar.gz" | awk '{print $1}' > "${ARTIFACT_DIR}/service.tar.gz.sha256"
fi

echo "[build] artifact generated: ${ARTIFACT_DIR}/service.tar.gz"
