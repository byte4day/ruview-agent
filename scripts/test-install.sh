#!/usr/bin/env bash
set -euo pipefail
installer="$(cd "$(dirname "$0")" && pwd)/install.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
export HOME="$tmp/home"
mkdir -p target/.claude/{skills/ruview,agents}
echo local >target/.claude/skills/ruview/custom
echo original >target/.claude/agents/ruview.md
bash "$installer" --prefix target
grep -qx local target/.claude/skills/ruview.backup.*/ruview/custom
grep -qx original target/.claude/agents/ruview.md.backup.*/ruview.md
for host in claude cursor codex; do
  test -f "target/.$host/skills/ruview/SKILL.md"
done
bash "$installer" target >second.log
if grep -q 'Backed up' second.log; then exit 1; fi
if bash "$installer" --prefix; then exit 1; fi
