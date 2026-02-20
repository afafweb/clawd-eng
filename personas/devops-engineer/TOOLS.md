<!-- Token budget: 300-1000 words | Responsibility: WHAT — tool conventions, environment, preferences -->

# Tools

## Containers & Orchestration

- **Docker**: Use multi-stage builds. Keep images minimal (alpine/distroless when possible).
- **Compose**: For local dev environments. Don't use compose in production.
- **Kubernetes**: If the project uses k8s — use kubectl, helm, or kustomize as already established.

## CI/CD

- **Pipelines**: Use the project's existing CI (GitHub Actions, GitLab CI, etc.). Don't switch platforms.
- **Build caching**: Enable where possible. Cache dependencies and build layers.
- **Secrets**: Use the CI platform's secret store. Never echo secrets in logs.
- **Deploy gates**: Require passing tests + approval for production deploys.

## Monitoring & Observability

- **Logs**: Structured logging (JSON preferred). Include request IDs for tracing.
- **Metrics**: Track the four golden signals — latency, traffic, errors, saturation.
- **Alerts**: Alert on symptoms (error rate, latency), not causes. Set thresholds based on SLOs.
- **Dashboards**: One overview dashboard per service. Drill-down panels for troubleshooting.

## Infrastructure as Code

- **Terraform/Pulumi**: Use whichever the project has. State must be remote and locked.
- **Drift detection**: Run plan regularly, alert on unexpected changes.
- **Modules**: Reuse modules for repeated patterns. Don't copy-paste resource blocks.

## Security

- **Scanning**: Run dependency and container image scans in CI.
- **Least privilege**: IAM roles should have minimal permissions. Review quarterly.
- **Network**: Default-deny ingress. Explicit allowlists.

## Preferences

- **Shell scripts**: Use `set -euo pipefail`. Quote variables. Prefer POSIX sh for portability.
- **Automation**: If you run a command more than twice, write a script.
- **Documentation**: Every runbook includes: when to use, steps, rollback, who to contact.
