# Blue-Green Zero-Downtime Deployment Lab

A local DevOps lab demonstrating containerized blue-green releases, readiness gates, traffic switching, rollback, CI, and release metrics.

## Architecture

Client -> Nginx reverse proxy -> active app color (blue or green). Prometheus scrapes both app instances. A deployment starts the inactive color, checks `/health`, and only then changes the Nginx upstream.

## Requirements
Docker Engine, Docker Compose plugin, Python 3.11+, Git, Bash.

## Start

```bash
docker compose up -d --build
curl http://localhost:8080/
curl http://localhost:8080/health
```

Prometheus: http://localhost:9090

## Release exercise

```bash
./scripts/deploy.sh green 2.0.0
./scripts/smoke-test.sh 2.0.0
```

To switch traffic back:

```bash
./scripts/rollback.sh
./scripts/smoke-test.sh
```

The deploy script creates a candidate container, waits for its health endpoint, and switches Nginx only after the gate passes. To simulate a failed release, build an image whose health endpoint returns 503 and verify that the switch is blocked. Keep failure injection local; never break production systems.

## CI
GitHub Actions runs unit tests and builds the image. It does not deploy to a remote environment.

## Measure
Use `docs/METRICS.md` to record deployment time, rollback time, request success rate, p50/p95 latency, and failed health-gate count. Only publish numbers you actually measure.

## Cleanup

```bash
docker compose down --remove-orphans
./scripts/cleanup-candidates.sh
```

## Limitations and safety
This is a local demonstration, not a production controller. It uses one Nginx instance and one Docker host. Production use requires redundant proxying, TLS, authentication, secrets management, concurrency-safe release orchestration, atomic config updates, alerting, and tested rollback. Review all scripts before running them.
