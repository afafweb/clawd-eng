# clawd-eng

Multi-persona configuration for [OpenClaw](https://openclaw.dev). Clone, setup, done.

## Quickstart

```bash
git clone https://github.com/YOUR_USER/clawd-eng.git
cd clawd-eng
./setup.sh
```

That's it. `setup.sh` asks your name, timezone, and preferences — then generates everything OpenClaw needs.

## What This Is

A repo that defines **6 personas** for your OpenClaw bot — one adaptive hub plus 5 specialists. You always talk to the hub. Switch personas mid-conversation by just asking.

| Persona | ID | Role |
|---|---|---|
| 🐾 **Hub** (default) | `hub` | Adaptive generalist — your always-on entry point |
| 🔧 Software Engineer | `swe` | Code, debug, review, ship |
| 📋 Product Manager | `pm` | Prioritize, spec, stakeholder comms |
| 🚀 DevOps Engineer | `devops` | Infra, CI/CD, monitoring, deploys |
| 🔬 Researcher | `research` | Deep dives, comparisons, analysis |
| 📅 Executive Assistant | `ea` | Calendar, email, life admin |

## Persona Switching

Just talk to your bot. No config changes, no restarts.

```
You:   "switch to PM"
Clawd: Switching to PM mode.

You:   "what would devops think about this architecture?"
Clawd: Thinking as DevOps... [adopts devops voice]

You:   "swe: refactor the auth module"
Clawd: Handing this to SWE for deeper work. [spawns sub-agent]

You:   "back to hub"
Clawd: Back to default mode.
```

**How it works:** Hub uses a hybrid approach:
- **Inline role-play** for advice, reviews, brainstorming — instant, keeps conversation history
- **Sub-agent delegation** for coding, file operations, deep research — spawns the real specialist with full context

## Directory Structure

```
clawd-eng/
├── setup.sh                  # Primary entry point — run this first
├── base/
│   ├── USER.md               # Template with [PLACEHOLDER] markers
│   └── BOOTSTRAP.md          # First-run ritual (persona-agnostic)
├── personas/
│   ├── hub/                  # Default entry point — handles persona switching
│   │   ├── persona.yaml
│   │   ├── SOUL.md           # Adaptive generalist personality
│   │   ├── AGENTS.md         # Switching protocol + persona roster
│   │   ├── TOOLS.md          # General-purpose tools; delegates specialist work
│   │   ├── IDENTITY.md
│   │   └── HEARTBEAT.md      # Meta-level checks across all domains
│   ├── software-engineer/
│   │   ├── persona.yaml      # Metadata: id, model, tools, heartbeat
│   │   ├── SOUL.md           # Personality, voice, values
│   │   ├── AGENTS.md         # Decision rules, workflows, protocols
│   │   ├── TOOLS.md          # Tool usage guidelines
│   │   ├── IDENTITY.md       # Name, emoji, tagline
│   │   └── HEARTBEAT.md      # Periodic check schedule
│   ├── product-manager/
│   ├── devops-engineer/
│   ├── researcher/
│   └── executive-assistant/
├── config/
│   └── example.openclaw.json5  # Reference config (advanced users)
├── scripts/
│   └── deploy.sh             # Remote deployment via rsync
└── user.yaml                 # Your answers (generated, gitignored)
```

After setup, each persona dir also gets:
- **USER.md** — generated from `base/USER.md` with your info filled in
- **BOOTSTRAP.md** — copied from `base/`; self-deletes after first conversation

## File Responsibilities

Each workspace file has a specific job. OpenClaw injects all of them into the agent's context at conversation start.

| File | Purpose | Injected To |
|---|---|---|
| **SOUL.md** | Core personality, voice, values, thinking style | All sessions |
| **AGENTS.md** | Decision rules, escalation flows, autonomy boundaries | All sessions (subagent: only this + TOOLS) |
| **TOOLS.md** | Tool usage guidelines, preferred workflows, conventions | All sessions (subagent: only this + AGENTS) |
| **IDENTITY.md** | Display name, emoji, one-line tagline | All sessions |
| **USER.md** | Who you are, communication preferences, standing instructions | All sessions |
| **HEARTBEAT.md** | What to check on each heartbeat cycle | Heartbeat only |
| **BOOTSTRAP.md** | First-run onboarding ritual — self-deletes after use | First session only |

## Token Budget

OpenClaw truncates workspace files at `bootstrapMaxChars` (default: 20,000 chars). All files combined should stay well under this limit.

**Guidelines per file:**
- **SOUL.md**: 100–150 words. Personality essence, not a biography.
- **AGENTS.md**: 150–200 words. Decision trees and protocols, not philosophy.
- **TOOLS.md**: 100–150 words. Concrete tool preferences and conventions.
- **IDENTITY.md**: 1–3 lines. Name + emoji + tagline.
- **USER.md**: 50–100 words. Preferences, not life story.
- **HEARTBEAT.md**: 50–100 words. Checklist, not prose.
- **BOOTSTRAP.md**: 100–150 words. Quick ritual, not a tutorial.

**Total per specialist: ~750 tokens (~3000 chars).** The hub is slightly larger (~1000 tokens) because its AGENTS.md carries the persona roster. The starter personas are written to these budgets.

## Creating a New Persona

1. Create a directory under `personas/`:

```bash
mkdir personas/my-persona
```

2. Create `persona.yaml` with metadata:

```yaml
id: mypersona                  # Short ID — used in config and deploy paths
name: "Clawd MyPersona"
description: "One-line description"

identity:
  name: "Clawd"
  theme: "your theme"
  emoji: "🎯"

model:
  primary: "anthropic/claude-sonnet-4-20250514"

tools:
  profile: "coding"            # coding | messaging | full

heartbeat:
  every: "30m"                 # How often to run heartbeat checks

suggested_bindings:
  - channel: "slack"
    context: "When to route here"
```

3. Create the workspace files: `SOUL.md`, `AGENTS.md`, `TOOLS.md`, `IDENTITY.md`, `HEARTBEAT.md`

4. Add the new persona to the hub's roster in `personas/hub/AGENTS.md` (so hub can switch to it)

5. Re-run setup to pick up the new persona:

```bash
./setup.sh
```

The new persona will be detected automatically and added to your OpenClaw config.

## Re-running Setup

`setup.sh` is safe to re-run. It reads your existing `user.yaml` as defaults — just press Enter to keep values. It regenerates `USER.md` files and updates your OpenClaw config with any new or changed personas.

```bash
./setup.sh                     # All personas
./setup.sh --personas swe,pm   # Only specific personas
```

## Advanced: Remote Deployment

If your OpenClaw bot runs on a different machine, use `scripts/deploy.sh` to sync persona files over SSH:

```bash
# Deploy all personas to a remote host
./scripts/deploy.sh --all --target user@mac-mini

# Deploy a single persona
./scripts/deploy.sh software-engineer --target user@mac-mini

# Preview what would be copied
./scripts/deploy.sh --all --target user@mac-mini --dry-run
```

The deploy script:
- Reads `persona.yaml` to determine the remote workspace directory (`~/.openclaw/workspace-{id}/`)
- Preserves runtime files on the remote (`memory/`, `MEMORY.md`, `skills/`, `canvas/`)
- Only copies `BOOTSTRAP.md` for new workspaces (avoids re-triggering the first-run ritual)
- Validates persona completeness before deploying
- Requires `--target` — it's remote-only. For local use, `setup.sh` points OpenClaw directly at this repo.

## Advanced: Manual Config

If you prefer to manage your OpenClaw config manually instead of using `setup.sh`, see [config/example.openclaw.json5](config/example.openclaw.json5) for a fully commented reference.

## Advanced: Direct Channel Bindings

The hub handles all persona routing by default. If you have distinct infrastructure channels (GitHub, PagerDuty, etc.) and want messages to go directly to specialists without hub intermediation, add bindings to your config:

```json5
bindings: [
  { channel: "github", agent: "swe" },
  { channel: "pagerduty", agent: "devops" },
  { channel: "email", agent: "ea" },
]
```

See `config/example.openclaw.json5` for the full set.

## License

MIT
