from __future__ import annotations

import hashlib
import json
from pathlib import Path


def compute_health_payload() -> dict[str, str]:
    cfg = Path("/app/staging_config.yaml").read_text(encoding="utf-8")
    fingerprint = hashlib.sha256(cfg.encode("utf-8")).hexdigest()[:12]
    return {"status": "ok", "config_fingerprint": fingerprint}


if __name__ == "__main__":
    print(json.dumps(compute_health_payload()))
