#!/usr/bin/env bash
# CI / local entrypoint for the RuView Actions agent.
set -euo pipefail

MODE="${1:-read}"
PROMPT_FILE="${2:-}"
OUT_DIR="${3:-./ruview-agent-out}"
case "$MODE" in
  read|doctor|claim-check) ;;
  *) echo "Expected read, doctor or claim-check" >&2; exit 2 ;;
esac
mkdir -p "$OUT_DIR"

if ! command -v node >/dev/null 2>&1; then
  echo "node is required" >&2
  exit 1
fi

if ! command -v ruview-harness >/dev/null 2>&1 && ! command -v ruview >/dev/null 2>&1; then
  npm install -g @ruvnet/ruview@latest @ruvnet/ruview-kernel@latest
fi

RUVIEW_BIN="$(command -v ruview 2>/dev/null || command -v ruview-harness)"

PROMPT=""
if [[ -n "$PROMPT_FILE" && -f "$PROMPT_FILE" ]]; then
  PROMPT="$(cat "$PROMPT_FILE")"
elif [[ -n "${RUVIEW_AGENT_PROMPT:-}" ]]; then
  PROMPT="$RUVIEW_AGENT_PROMPT"
else
  PROMPT="Summarize local RuView readiness from doctor output."
fi

{
  echo "# RuView agent report"
  echo
  echo "- mode: \`$MODE\`"
  echo "- time: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "- node: $(node -v)"
  echo "- cli: $RUVIEW_BIN"
  echo
  echo "## Prompt"
  echo
  echo '```'
  printf '%s\n' "$PROMPT"
  echo '```'
  echo
  echo "## Doctor"
  echo
  echo '```'
  "$RUVIEW_BIN" doctor 2>&1 || true
  echo '```'
  echo

  case "$MODE" in
    doctor)
      echo "## Mode: doctor only"
      ;;
    claim-check)
      echo "## Claim-check"
      echo
      echo '```'
      "$RUVIEW_BIN" claim-check --text "$PROMPT" 2>&1 || true
      echo '```'
      ;;
    read)
      echo "## Claim-check (prompt)"
      echo
      echo '```'
      "$RUVIEW_BIN" claim-check --text "$PROMPT" 2>&1 || true
      echo '```'
      echo
      echo "## Guidance (sensing)"
      echo
      echo '```'
      "$RUVIEW_BIN" guidance --topic sensing --query "operator readiness" 2>&1 || true
      echo '```'
      ;;
  esac

  echo
  echo "## Notes"
  echo
  echo "- Actions fallback is read-only: no flash, train, or calibrate."
  echo "- Device vitals and accuracy numbers need MEASURED / CLAIMED / SYNTHETIC tags."
} | tee "$OUT_DIR/report.md"

echo "Wrote $OUT_DIR/report.md"
