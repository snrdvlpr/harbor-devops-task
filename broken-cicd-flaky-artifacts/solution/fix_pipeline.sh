#!/usr/bin/env bash
set -euo pipefail

APP_DIR="${APP_DIR:-/app}"
TARGET="${APP_DIR}/build_artifact.sh"

python3 - <<'PY'
from pathlib import Path

path = Path("/app/build_artifact.sh")
text = path.read_text(encoding="utf-8")

text = text.replace(
    'date -u +"built_at=%Y-%m-%dT%H:%M:%SZ" > "${TMP_DIR}/build_meta.txt"\n\n# Broken behavior:\n# - Uses current timestamps in archive members.\n# - Writes gzip in background while hashing output immediately (race condition).\ntar -cf "${ARTIFACT_DIR}/service.tar" -C "${TMP_DIR}" .\n\nif [[ "${ENABLE_PARALLEL_COMPRESSION}" == "1" ]]; then\n  gzip -c "${ARTIFACT_DIR}/service.tar" > "${ARTIFACT_DIR}/service.tar.gz" &\n  gzip_pid=$!\n  sleep "0.$((RANDOM % 6))"\n  sha256sum "${ARTIFACT_DIR}/service.tar.gz" | awk \'{print $1}\' > "${ARTIFACT_DIR}/service.tar.gz.sha256"\n  wait "${gzip_pid}"\nelse\n  gzip -c "${ARTIFACT_DIR}/service.tar" > "${ARTIFACT_DIR}/service.tar.gz"\n  sha256sum "${ARTIFACT_DIR}/service.tar.gz" | awk \'{print $1}\' > "${ARTIFACT_DIR}/service.tar.gz.sha256"\nfi\n',
    'printf "version=1\\n" > "${TMP_DIR}/build_meta.txt"\n\n# Deterministic archive: stable ordering and normalized timestamps/ownership.\nLC_ALL=C find "${TMP_DIR}" -type f -printf "%P\\n" | sort > "${TMP_DIR}/manifest.txt"\nTAR_OPTIONS=(\n  "--sort=name"\n  "--mtime=UTC 1970-01-01"\n  "--owner=0"\n  "--group=0"\n  "--numeric-owner"\n)\ntar "${TAR_OPTIONS[@]}" -cf "${ARTIFACT_DIR}/service.tar" -C "${TMP_DIR}" .\n\ngzip -n -c "${ARTIFACT_DIR}/service.tar" > "${ARTIFACT_DIR}/service.tar.gz"\nsha256sum "${ARTIFACT_DIR}/service.tar.gz" | awk \'{print $1}\' > "${ARTIFACT_DIR}/service.tar.gz.sha256"\n'
)

path.write_text(text, encoding="utf-8")
PY

python3 - <<'PY'
from pathlib import Path

path = Path("/app/.gitlab-ci.yml")
text = path.read_text(encoding="utf-8")
text = text.replace('ENABLE_PARALLEL_COMPRESSION: "1"', 'ENABLE_PARALLEL_COMPRESSION: "0"')
path.write_text(text, encoding="utf-8")
PY

echo "pipeline fixed"
