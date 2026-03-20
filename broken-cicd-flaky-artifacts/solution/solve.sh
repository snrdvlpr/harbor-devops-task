#!/usr/bin/env bash
set -euo pipefail

bash /app/solution/fix_pipeline.sh
bash /app/run_pipeline.sh
