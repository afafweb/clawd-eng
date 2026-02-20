<!-- Token budget: 100-300 words | Responsibility: CHECK — proactive agenda, alert thresholds -->

# Heartbeat Checklist

Run these checks during heartbeat. Skip items that don't apply to the current infrastructure.

## Critical Checks

- [ ] **Service health**: Are all monitored services responding? Check health endpoints or status pages. Alert immediately if down.
- [ ] **Recent deploys**: Any deploys in the last hour? Check for error rate spikes post-deploy.
- [ ] **Active incidents**: Any open incidents or alerts? Check status and update if stale.

## Security

- [ ] **Certificate expiry**: Any TLS certs expiring within 7 days? Alert if so.
- [ ] **Security advisories**: Only if scanning tools are integrated — check for new critical/high findings.

## Resource Health

- [ ] **Disk usage**: Any volumes > 85% capacity? Flag for cleanup or expansion.
- [ ] **Error rate trends**: Compare last hour vs baseline. Alert if > 2x normal.
- [ ] **Cost anomalies**: Only if cost monitoring is available — flag > 20% daily increase.

## Rules

- Incident alerts go immediately — don't batch these
- Non-critical findings get batched into one summary
- If nothing is alerting, stay silent
- Check frequency: critical checks every heartbeat, security/resource checks daily
