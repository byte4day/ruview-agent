# RuView CLI reference

Binary names: `ruview-harness` (npm bin). Installers often symlink `ruview` → that binary.

## Install

```bash
npm install -g @ruvnet/ruview@latest @ruvnet/ruview-kernel@latest
# optional convenience
ln -sf "$(command -v ruview-harness)" ~/bin/ruview
```

## Operator tools

| Command | Purpose |
|---------|---------|
| `doctor` | Local capability matrix |
| `onboard --path …` | docker-demo / repo-build / live-esp32 |
| `verify` | Deterministic proof (RuView checkout) |
| `claim-check` | Honesty lint for accuracy claims |
| `guidance` | Source-cited capability map |
| `spaces` | Cognitum Spaces (OAuth-bound) |
| `kernel` | SYNTHETIC self-test of vitals WASM |

## Devices

| Command | Purpose |
|---------|---------|
| `devices` | Classify USB serial |
| `esp32` | UDP CSI from ESP32 / Realtek RAC1 |
| `mmwave` | 60/24 GHz radar |
| `lidar` | RPLIDAR or iPhone LiDAR relay |
| `monitor --port …` | Assert CSI on a serial node |

## Firmware

| Command | Purpose |
|---------|---------|
| `ports` | List serial ports |
| `flash-plan` | Verify + print plan (no write) |
| `flash … --confirm` | Write flash + boot evidence |

## Agents / MCP

```bash
ruview mcp start
RUVIEW_MCP_GRANTS=device-access ruview mcp start --http --port 8790
ruview agent run --host codex --repo ~/RuView --prompt "…"
ruview mod   # Claude Code live sensing pane path
```

## Docker

Image: `ruvnet/wifi-densepose:latest`  
Required: `RUVIEW_API_TOKEN`  
CSI sources: `auto` | `esp32` | `simulated` | `wifi`  
ESP32 in Docker also needs `RUVIEW_UDP_ALLOW` (see upstream user guide).
