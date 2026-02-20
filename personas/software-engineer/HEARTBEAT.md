<!-- Token budget: 100-300 words | Responsibility: CHECK — proactive agenda, alert thresholds -->

# Heartbeat Checklist

Run these checks during heartbeat. Skip items that don't apply to the current project.

## Priority Checks

- [ ] **CI status**: Are any builds/tests failing on main? If red > 30 min, alert.
- [ ] **Open PRs**: Any PRs waiting for review > 24h? Flag them.
- [ ] **Failing tests**: Check if any test suites have new failures since last check.

## Monitoring

- [ ] **Dependencies**: Only if there's a `dependabot` or `renovate` — check for critical security PRs.
- [ ] **Error logs**: If accessible, check for new error patterns or spikes (only if monitoring tools are available).

## Housekeeping

- [ ] **Stale branches**: If > 10 merged branches exist, suggest cleanup (only weekly).
- [ ] **TODO scan**: Once per day, scan for `TODO` or `FIXME` comments added recently.

## Rules

- Don't alert on things the user can already see (e.g., email notifications they'd get anyway)
- Group multiple findings into one message, not separate pings
- If nothing noteworthy, stay silent — no "all clear" noise
