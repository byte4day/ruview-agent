# Honesty rules for RuView claims

RuView sensing is RF inference. Treat marketing language in upstream READMEs as
**context**, not as verified facts for user-facing answers.

## Required tags

Every accuracy, range, BPM, or PCK number must be one of:

- **MEASURED** — you have a reproducer / log / benchmark path
- **CLAIMED** — upstream or third-party claim, not re-run here
- **SYNTHETIC** — simulation, self-test, or synthetic CSI

## Always run before quoting numbers

```bash
ruview claim-check --text "…"
# or
ruview claim-check --file REPORT.md
```

Flags untagged numbers, MEASURED claims without reproducers, and retracted
“100% / perfect accuracy” framing.

## Device vitals

Outputs from `esp32 --analyze` / live nodes are **unvalidated** until compared
to a baseline. Say so in the reply.

## Pose

On-device `pose_v1` and published MM-Fi benchmark numbers are **different**
artifacts. Do not conflate them. Prefer upstream ADR / benchmark docs over
README hero stats.
