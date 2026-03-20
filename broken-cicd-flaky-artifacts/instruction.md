You are working inside a broken CI/CD simulation in `/app`.

The pipeline intermittently fails in staging because the build artifact is inconsistent or corrupted between stages.

Your goal is to make the pipeline robust and deterministic.

## What success looks like

1. The pipeline (`/app/run_pipeline.sh`) succeeds consistently across repeated runs.
2. The produced artifact checksum is stable across runs when inputs do not change.
3. Artifact integrity validation is enforced before deployment.
4. A simulated transfer glitch still fails in a controlled way with a clear integrity error.

## Constraints

- Do not modify files under `/tests`.
- Work only in `/app`.
- Keep the task realistic: fix root causes, do not bypass verification.
- Do not hardcode expected checksum values.

## Useful files

- `/app/.gitlab-ci.yml`
- `/app/build_artifact.sh`
- `/app/deploy.sh`
- `/app/run_pipeline.sh`
- `/app/microservice.py`
- `/app/staging_config.yaml`
- `/app/logs/build.log`
- `/app/logs/deploy.log`
