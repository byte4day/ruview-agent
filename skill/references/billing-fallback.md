# Billing fallback → GitHub Actions

Use this when a **paid local host** (Cursor, Claude Code, Codex) cannot continue:

- “You’ve hit your usage limit” / billing / quota / rate limit
- User says the paid session is done and work should finish on Actions
- Local agent run fails with auth/billing errors after a successful RuView task setup

## Goal

Keep RuView operator work moving on **GitHub Actions** using this public
`ruview-agent` workflow, without burning more paid tokens.

## Dispatch

Replace `<owner>` with the GitHub owner of the published repo (see README).

```bash
# Prefer the installed clone if present
REPO="${RUVIEW_AGENT_REPO:-$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null)}"
# Fallback: set explicitly once after publish
REPO="${REPO:-byte4day/ruview-agent}"

gh workflow run ruview-agent.yml --repo "$REPO" \
  -f prompt="$(cat <<'EOF'
Run ruview doctor summary, then claim-check any accuracy wording in the prompt.
Task: <paste the remaining user task here>
EOF
)" \
  -f mode="read"
```

Modes:

| `mode` | Behavior |
|--------|----------|
| `read` | Default. Doctor, guidance, claim-check, verify (no flash/train) |
| `doctor` | Diagnostics only |
| `claim-check` | Lint prompt / attached text for honesty |

Writes (flash, train, calibrate) stay **local** — never via Actions fallback.

## Wait and collect

```bash
gh run list --repo "$REPO" --workflow=ruview-agent.yml --limit 3
gh run watch <run-id> --repo "$REPO"
gh run view <run-id> --repo "$REPO" --log
# artifact (if uploaded)
gh run download <run-id> --repo "$REPO" -n ruview-agent-report
```

## What the workflow does

1. Sets up Node 22
2. Installs `@ruvnet/ruview` (+ kernel)
3. Runs `ruview doctor` (non-fatal)
4. Runs the selected mode against the prompt
5. Uploads `report.md` as an artifact

## Agent duty

When you detect billing failure mid-task:

1. Tell the user you are switching to the Actions RuView agent.
2. Dispatch with a self-contained prompt (no reliance on prior chat memory).
3. Return the run URL and a short summary from the log/artifact.
4. Do not invent sensing results the workflow did not print.
