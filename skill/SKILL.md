---
name: ruview
description: >-
  Operate RuView (WiFi DensePose / spatial sensing): onboard, doctor, devices,
  ESP32 CSI, vitals honesty checks, Docker demo, firmware flash plans, MCP, and
  Cognitum Spaces. Use when the user mentions RuView, wifi-densepose, CSI nodes,
  contactless vitals, Home Assistant RuView, or @ruvnet/ruview. Also use when
  Cursor/Claude/Codex billing is exhausted and work should continue via the
  GitHub Actions RuView agent fallback.
---

# RuView

RuView turns commodity WiFi CSI into presence, motion, and contactless vitals.
It is **not a camera**. Never present outputs as camera-grade. Tag every accuracy
number as **MEASURED**, **CLAIMED**, or **SYNTHETIC**.

## When to load this skill

- RuView / wifi-densepose / ESP32 CSI / mmWave / Home Assistant RuView tasks
- `npx @ruvnet/ruview` / `ruview` / `ruview-harness` CLI work
- Billing exhausted on Cursor, Claude Code, or Codex → hand off to GitHub Actions
  (see [billing-fallback.md](references/billing-fallback.md))

## Local paths (this machine)

| Item | Path |
|------|------|
| Source checkout | `~/RuView` (upstream: https://github.com/ruvnet/RuView) |
| Operator CLI | `ruview` → `ruview-harness` (`@ruvnet/ruview`) |
| Kernel | `@ruvnet/ruview-kernel` |
| Python venv | `~/RuView/.venv` (`ruview`, `esptool`) |
| Docker image | `ruvnet/wifi-densepose:latest` |
| This skill repo | clone of `ruview-agent` (install via `scripts/install.sh`) |

Prefer Node from nvm (`PATH` with `~/.nvm/versions/node/*/bin` before Cursor’s bundled Node).

## First actions

1. `ruview doctor` — fix WARNs that block the task; ignore USB warns if no hardware.
2. Pick a path with `ruview onboard --path docker-demo|repo-build|live-esp32`.
3. For any accuracy claim: `ruview claim-check --text "…"` or `--file REPORT.md`.
4. For deterministic proof (in a RuView checkout): `ruview verify`.

## Command map

```bash
ruview doctor
ruview onboard --path docker-demo
ruview devices
ruview esp32 --seconds 10
ruview esp32 --seconds 45 --analyze    # needs kernel; vitals = unvalidated device labels
ruview mmwave --source esphome --host <ip>
ruview claim-check --file REPORT.md
ruview verify                          # inside RuView repo
ruview mcp start                       # stdio MCP
RUVIEW_MCP_GRANTS=device-access ruview mcp start --http
```

Docker demo (token required; container exits 64 without it):

```bash
export RUVIEW_API_TOKEN=$(openssl rand -hex 32)
docker run --rm -p 127.0.0.1:3000:3000 -p 127.0.0.1:3001:3001 \
  -e RUVIEW_API_TOKEN -e CSI_SOURCE=simulated \
  ruvnet/wifi-densepose:latest
# UI: http://127.0.0.1:3000
```

Python API (venv):

```bash
source ~/RuView/.venv/bin/activate
python -c "from ruview import BreathingExtractor; print(BreathingExtractor.esp32_default())"
```

Hardware flash never runs over HTTP MCP. Flash needs `--confirm` and a local serial port.
Details: [cli.md](references/cli.md), honesty: [honesty.md](references/honesty.md).

## Safety / honesty

- Agent / MCP defaults are **read-only**. Writes need explicit user confirm.
- Device vitals are **unvalidated** until MEASURED against a baseline.
- Do not invent accuracy, customers, or “works through walls at X m” claims.
- Never commit secrets from `/etc/ubits/`, `.env`, or credential stores.
- Firmware flash and calibration: local only, with `--confirm`.

## Billing fallback → GitHub Actions

When Cursor, Claude Code, or Codex hits **user billing / quota / rate-limit** errors,
or the user says the paid session is done and work should continue on Actions:

1. Do **not** keep retrying the paid host.
2. Follow [billing-fallback.md](references/billing-fallback.md).
3. Dispatch the public workflow from the `ruview-agent` repo:

```bash
gh workflow run ruview-agent.yml \
  --repo <owner>/ruview-agent \
  -f prompt="..." \
  -f mode="read"
```

4. Wait, then pull the run log / artifact and continue from that evidence.

## Related upstream

- RuView README / user guide in `~/RuView`
- npm: `@ruvnet/ruview`, `@ruvnet/ruview-kernel`
- Upstream skills under `~/RuView/harness/ruview/skills/` (onboard, verify, train-pose, …)
- Models: https://huggingface.co/ruvnet/wifi-densepose-pretrained
