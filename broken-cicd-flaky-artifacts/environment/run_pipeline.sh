#!/usr/bin/env bash
set -euo pipefail

APP_DIR="${APP_DIR:-/app}"
LOG_DIR="${APP_DIR}/logs"
mkdir -p "${LOG_DIR}" "${APP_DIR}/artifact"

{
  echo "== BUILD START =="
  bash "${APP_DIR}/build_artifact.sh"
  echo "== BUILD END =="
} > "${LOG_DIR}/build.log" 2>&1

python3 -m py_compile "${APP_DIR}/microservice.py"

{
  echo "== DEPLOY START =="
  bash "${APP_DIR}/deploy.sh"
  echo "== DEPLOY END =="
} > "${LOG_DIR}/deploy.log" 2>&1
