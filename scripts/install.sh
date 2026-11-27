#!/usr/bin/env bash
# Install RuView skill + agents into Claude Code, Cursor, and Codex.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PREFIX="${1:-$HOME}"
# allow: ./install.sh --prefix /home/ua
if [[ "${1:-}" == "--prefix" ]]; then
  PREFIX="${2:?--prefix needs a path}"
fi

AGENTS_SKILL="$PREFIX/.agents/skills/ruview"
CLAUDE_SKILL="$PREFIX/.claude/skills/ruview"
CURSOR_SKILL="$PREFIX/.cursor/skills/ruview"
CODEX_SKILL="$PREFIX/.codex/skills/ruview"

CLAUDE_AGENT="$PREFIX/.claude/agents/ruview.md"
CURSOR_AGENT="$PREFIX/.cursor/agents/ruview.md"
CODEX_AGENT="$PREFIX/.codex/agents/ruview.toml"

mkdir -p \
  "$PREFIX/.agents/skills" \
  "$PREFIX/.claude/skills" "$PREFIX/.claude/agents" \
  "$PREFIX/.cursor/skills" "$PREFIX/.cursor/agents" \
  "$PREFIX/.codex/skills" "$PREFIX/.codex/agents" \
  "$PREFIX/bin"

# Canonical skill copy (not symlink to repo — survives repo moves; re-run to refresh)
rm -rf "$AGENTS_SKILL"
mkdir -p "$AGENTS_SKILL"
cp -a "$ROOT/skill/." "$AGENTS_SKILL/"

link_skill() {
  local dest="$1"
  rm -rf "$dest"
  ln -sfn "$AGENTS_SKILL" "$dest"
}

link_skill "$CLAUDE_SKILL"
link_skill "$CURSOR_SKILL"
link_skill "$CODEX_SKILL"

cp -f "$ROOT/agents/claude.md" "$CLAUDE_AGENT"
cp -f "$ROOT/agents/cursor.md" "$CURSOR_AGENT"
cp -f "$ROOT/agents/codex.toml" "$CODEX_AGENT"

# Convenience CLI symlink if npm package is present
if command -v ruview-harness >/dev/null 2>&1; then
  ln -sfn "$(command -v ruview-harness)" "$PREFIX/bin/ruview"
fi

# Record which GitHub repo to use for Actions fallback (best-effort)
if command -v gh >/dev/null 2>&1; then
  if name="$(git -C "$ROOT" remote get-url origin 2>/dev/null | sed -E 's#.*github.com[:/](.+)(\.git)?$#\1#' | sed 's/\.git$//')"; then
    if [[ -n "$name" && "$name" != *"github.com"* ]]; then
      mkdir -p "$PREFIX/.config/ruview"
      echo "$name" > "$PREFIX/.config/ruview/agent-repo"
      echo "RUVIEW_AGENT_REPO=$name" > "$PREFIX/.config/ruview/agent-repo.env"
    fi
  fi
fi

cat <<EOF
Installed RuView skill + agents:

  skill:  $AGENTS_SKILL
  claude: $CLAUDE_SKILL  +  $CLAUDE_AGENT
  cursor: $CURSOR_SKILL  +  $CURSOR_AGENT
  codex:  $CODEX_SKILL   +  $CODEX_AGENT

Invoke agents as "ruview" in each host. Billing fallback: see skill references/billing-fallback.md
EOF
