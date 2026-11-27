# RuView agent + skill

Cross-host **skill** and **agent** for [RuView](https://github.com/ruvnet/RuView) (WiFi DensePose / CSI sensing), wired for:

- **Claude Code** — `~/.claude/skills/ruview` + `~/.claude/agents/ruview.md`
- **Cursor** — `~/.cursor/skills/ruview` + `~/.cursor/agents/ruview.md`
- **Codex** — `~/.codex/skills/ruview` + `~/.codex/agents/ruview.toml`
- **GitHub Actions** — read-only fallback when Cursor / Claude / Codex **billing or quota is hit**

## Install on a machine

```bash
git clone https://github.com/byte4day/ruview-agent.git
cd ruview-agent
./scripts/install.sh
```

Also install the upstream operator CLI (recommended):

```bash
npm install -g @ruvnet/ruview@latest @ruvnet/ruview-kernel@latest
```

Then invoke the **ruview** agent in Claude Code, Cursor, or Codex, or ask the main agent to load the `ruview` skill.

## Billing fallback

When a paid host refuses further work:

```bash
gh workflow run billing-fallback.yml \
  --repo byte4day/ruview-agent \
  -f mode=read \
  -f prompt="Self-contained remaining task here…"
```

Or `ruview-agent.yml` with the same inputs. Download the `ruview-*-report` artifact when the run finishes.

Flash / train / calibrate stay **local** — Actions modes are read-only (`read`, `doctor`, `claim-check`).

## Layout

```text
skill/SKILL.md              Shared skill (Claude / Cursor / Codex)
skill/references/           CLI, honesty, billing fallback, install paths
agents/claude.md            Claude Code agent
agents/cursor.md            Cursor agent
agents/codex.toml           Codex agent
scripts/install.sh          Install into ~/.agents, ~/.claude, ~/.cursor, ~/.codex
scripts/run-agent.sh        Actions / CI entrypoint
.github/workflows/          ruview-agent.yml + billing-fallback.yml
```

## Honesty

WiFi sensing is not a camera. Tag accuracy as **MEASURED** / **CLAIMED** / **SYNTHETIC**. Run `ruview claim-check` before quoting numbers.

## License

MIT
