# Install paths (Claude Code · Cursor · Codex)

Canonical skill lives in the shared agents tree; other hosts symlink to it.

```text
~/.agents/skills/ruview/          ← SKILL.md + references/
~/.claude/skills/ruview        → symlink
~/.cursor/skills/ruview        → symlink
~/.codex/skills/ruview         → symlink

~/.claude/agents/ruview.md
~/.cursor/agents/ruview.md
~/.codex/agents/ruview.toml
```

Run from a clone:

```bash
./scripts/install.sh
# or
./scripts/install.sh --prefix "$HOME"
```

Environment:

| Variable | Meaning |
|----------|---------|
| `RUVIEW_ROOT` | Override RuView source (`~/RuView`) |
| `RUVIEW_AGENT_REPO` | `owner/name` for Actions fallback |
| `PATH` | Include nvm Node + `~/bin` so `ruview` resolves |
