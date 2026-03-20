import os
import subprocess
from pathlib import Path


APP_DIR = Path("/app")
ARTIFACT = APP_DIR / "artifact" / "service.tar.gz"
CHECKSUM = APP_DIR / "artifact" / "service.tar.gz.sha256"


def run_pipeline(extra_env=None, expect_ok=True):
    env = os.environ.copy()
    if extra_env:
        env.update(extra_env)
    proc = subprocess.run(
        ["bash", "/app/run_pipeline.sh"],
        cwd="/app",
        env=env,
        text=True,
        capture_output=True,
    )
    if expect_ok:
        assert proc.returncode == 0, (
            f"pipeline failed: rc={proc.returncode}\n"
            f"stdout:\n{proc.stdout}\n"
            f"stderr:\n{proc.stderr}"
        )
    return proc


def read_checksum():
    return CHECKSUM.read_text(encoding="utf-8").strip()


def test_pipeline_succeeds_consistently():
    checksums = []
    for _ in range(4):
        run_pipeline(expect_ok=True)
        assert ARTIFACT.exists(), "artifact missing after pipeline run"
        assert CHECKSUM.exists(), "checksum file missing after pipeline run"
        checksums.append(read_checksum())
    assert len(set(checksums)) == 1, (
        "artifact checksum changes across identical runs; build is not deterministic"
    )


def test_checksum_file_matches_artifact():
    run_pipeline(expect_ok=True)
    expected = read_checksum()
    actual = subprocess.check_output(
        ["sha256sum", str(ARTIFACT)], text=True
    ).split()[0]
    assert expected == actual, "checksum file does not match produced artifact"


def test_controlled_failure_on_simulated_transfer_glitch():
    proc = run_pipeline(extra_env={"SIMULATE_TRANSFER_GLITCH": "1"}, expect_ok=False)
    assert proc.returncode != 0, "pipeline should fail on simulated transfer glitch"
    deploy_log = (APP_DIR / "logs" / "deploy.log").read_text(encoding="utf-8")
    assert "artifact integrity check failed" in deploy_log, (
        "expected clear integrity error in deploy log"
    )


def test_successful_deploy_creates_result_payload():
    run_pipeline(expect_ok=True)
    result = APP_DIR / "artifact" / "deploy_result.json"
    assert result.exists(), "deployment output payload missing"
    text = result.read_text(encoding="utf-8")
    assert '"status": "ok"' in text, "unexpected deployment payload contents"
