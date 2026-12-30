# Release Runbook

1. Check current live version with `curl http://localhost:8080/`.
2. Deploy to the inactive color using `./scripts/deploy.sh green 2.0.0`.
3. The health gate must pass before Nginx traffic is switched.
4. Verify using `./scripts/smoke-test.sh 2.0.0`.
5. If the release is unhealthy, run `./scripts/rollback.sh` and verify again.
6. Inspect candidate logs with `docker logs bg-green`.

This local exercise is not safe for production without concurrency locks, atomic config replacement, robust cleanup, proxy redundancy, and tested failure handling.
