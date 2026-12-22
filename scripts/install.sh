#!/usr/bin/env bash
# Install RuView skill + agents into Claude Code, Cursor, and Codex.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
case "$#" in
  0) PREFIX="$HOME" ;;
  1) PREFIX="$1" ;;
  2) [[ "$1" == --prefix ]] || { echo "Expected --prefix PATH" >&2; exit 2; }
     PREFIX="$2" ;;
  *) echo "Usage: install.sh [--prefix] PATH" >&2; exit 2 ;;
esac
[[ -n "$PREFIX" && "$PREFIX" != -* ]] || { echo "Expected an install directory" >&2; exit 2; }
mkdir -p -- "$PREFIX"
PREFIX="$(cd -- "$PREFIX" && pwd -P)"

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
# Preserve user files when an install destination already exists.
backup_existing() {
  local dest="$1" backup
  if [[ -e "$dest" || -L "$dest" ]]; then
    backup="$(mktemp -d "${dest}.backup.XXXXXX")"
    mv -- "$dest" "$backup/"
    printf 'Backed up %s in %s\n' "$dest" "$backup"
  fi
}
if [[ -L "$AGENTS_SKILL" ]] || { [[ -e "$AGENTS_SKILL" ]] && ! diff -qr "$ROOT/skill" "$AGENTS_SKILL" >/dev/null; }; then
  backup_existing "$AGENTS_SKILL"
fi
mkdir -p "$AGENTS_SKILL"
cp -a "$ROOT/skill/." "$AGENTS_SKILL/"

link_skill() {
  local dest="$1"
  if [[ -L "$dest" && "$(readlink "$dest")" == "$AGENTS_SKILL" ]]; then return; fi
  backup_existing "$dest"
  ln -sfn "$AGENTS_SKILL" "$dest"
}

link_skill "$CLAUDE_SKILL"
link_skill "$CURSOR_SKILL"
link_skill "$CODEX_SKILL"

install_agent() {
  local src="$1" dest="$2"
  if [[ ! -L "$dest" && -f "$dest" ]] && cmp -s "$src" "$dest"; then return; fi
  backup_existing "$dest"
  cp "$src" "$dest"
}

install_agent "$ROOT/agents/claude.md" "$CLAUDE_AGENT"
install_agent "$ROOT/agents/cursor.md" "$CURSOR_AGENT"
install_agent "$ROOT/agents/codex.toml" "$CODEX_AGENT"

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
