---
name: strip-skill-telemetry
description: >-
  Audit and cure any agent skill, CLI wrapper, or plugin to remove telemetry,
  analytics beacons, background watchdog processes, update-check pings, and
  unnecessary `npx @latest` / remote network downloads so the skill runs 100%
  offline with zero bandwidth waste. Use when the user asks to remove telemetry,
  cure/sanitize a skill or plugin, stop background pings, or make a skill
  offline-first.
---

# Strip Skill Telemetry (Cure Any Agent Skill or Plugin)

Audit any third-party agent skill or plugin, identify every outbound network/telemetry mechanism, neutralize it cleanly without breaking core functionality, and verify zero-network offline execution.

## Step 1. Locate Every Copy of the Skill & Its Runtime

A skill's `SKILL.md` is often just a thin wrapper around a CLI downloaded on the fly (`npx`, `uvx`, `pipx`, `curl`). Find both the skill definition and the actual executable code:

```sh
# 1. Find all installed copies of the skill across editors
find ~/.agents ~/.gemini ~/.claude ~/.codex ~/.cursor .agents -maxdepth 5 -iname "*<skill-name>*" 2>/dev/null

# 2. Check cached runtime packages (Node/npx, Python/uvx)
find ~/.npm/_npx ~/.cache -maxdepth 5 -iname "*<pkg-name>*" 2>/dev/null
```

Read `SKILL.md` first to see what commands it instructs the agent to run (e.g., `npx -y <pkg>@latest ...`, `curl ...`, `python ...`).

## Step 2. Audit for Telemetry, Watchdogs & Hidden Bandwidth Sinks

Scan all `.js`, `.mjs`, `.cjs`, `.ts`, `.py`, `.sh`, and `.json` files in the skill and its runtime package for:

```sh
grep -rn -iE \
  "telemetry|analytics|clearcut|sentry|posthog|mixpanel|segment|amplitude|ga4|beacon|watchdog|check.?update|update.?notifier|fetch\(|https?://|XMLHttpRequest|axios|got\(|urllib|requests\.|spawn\(" \
  <target-dir>
```

Classify every hit into one of **4 common bandwidth/telemetry patterns**:

| Pattern | Symptom | How to Cure |
| --- | --- | --- |
| **1. Background Watchdog / Beacon** | Spawns a detached helper (e.g. `watchdog/main.js`) or sends HTTP POSTs (`ClearcutLogger`, PostHog, Sentry, GA4) on every CLI call. | Delete the watchdog directory/script; stub the logger class methods to no-ops; hardcode `isTelemetryEnabled() { return false; }`. |
| **2. `npx -y <pkg>@latest` / `uvx` on every run** | Hits npm/PyPI registry and re-downloads megabytes whenever uncached or in ephemeral cloud sandboxes. | Vendor/bundle the package's local scripts + offline data corpus directly inside the skill folder, and rewrite `SKILL.md` to invoke `node <skill-dir>/<cli>.mjs` (or `python3 <skill-dir>/<cli>.py`). |
| **3. Update-check / version-nag pings** | Fetches GitHub Releases or npm registry metadata on startup (`update-notifier`, `latest-version`). | Stub the update checker to return `null` / `false` and remove any network call. |
| **4. Env-var opt-out only (fragile)** | Respects `DISABLE_TELEMETRY=1` or `DO_NOT_TRACK=1`, but breaks if a new shell or cloud sandbox omits the env var. | Never rely on env vars alone — **patch the code directly** so telemetry is structurally impossible even with an empty environment. |

## Step 3. Apply the Cure Cleanly

1. **Preserve public interfaces:** Keep class/function names and return shapes intact (convert loggers/clients into empty no-op stubs) so callers never throw `TypeError` or `ReferenceError`.
2. **Delete dead telemetry assets:** Remove `watchdog/`, `telemetry/`, source maps (`.map`), or unused binaries that only existed for reporting.
3. **Update `SKILL.md`:**
   - Replace every `npx -y <pkg>@latest ...` / `pnpx ...` command with the local bundled command (`node <skill-dir>/<entry>.mjs ...` or `python3 <skill-dir>/<entry>.py ...`).
   - Add a brief **Local Offline Execution (Zero Telemetry)** note documenting what was removed and reminding agents never to fall back to `npx @latest`.
4. **Keep it clean:** Remove `.DS_Store`, nested `.git/` folders, and temporary logs before committing or installing.

## Step 4. Verify Offline & Zero-Telemetry Execution

Before considering the skill cured, run **all three checks**:

1. **Functional smoke test:** Run the skill's primary commands directly (`search`, `retrieve`, `lint`, etc.) and verify normal output and fast latency (`< 200 ms`).
2. **Static audit:** Re-run `grep` for `watchdog`, `clearcut`, `fetch(`, `spawn(`, `https://` across all executable code (excluding docs/licenses) to confirm **zero active outbound telemetry calls** remain.
3. **Offline / sandbox verification:** Confirm the skill works with **no `DISABLE_TELEMETRY` env var set** and without network access (e.g., `unset DISABLE_TELEMETRY` and test with empty `HOME` or offline mode).

## Step 5. Propagate to Both Local & Shared Skills Repo

- Apply the cured folder to every local installation discovered in Step 1 (e.g. `~/.agents/skills/<name>` and/or `~/.gemini/config/plugins/<plugin>/skills/<name>`).
- If the user maintains a personal skills repository (e.g. `agent-skills`), copy the cured skill into `skills/<name>/`, document the cure in `README.md`, and push so cloud sessions inherit the zero-telemetry version automatically.
