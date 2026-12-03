---
name: interactive-explainer
description: >-
  Build self-contained, offline-capable, animated interactive HTML5/SVG tutorials
  and explainers grounded in real codebase data, with 3-level audience lenses
  (Kid / Curious / Engineer), procedural Web Audio SFX, narrated "Video Mode"
  (ElevenLabs MCP or Web Speech fallback), and Playwright visual verification.
  Use when the user asks to create an interactive tutorial, animated visual
  explainer, architecture walkthrough, sequence animation, or data-driven
  educational HTML page for any software project, ML model, system, or workflow.
---

# Interactive Animated Explainer Builder

Create rich, single-file, 100 % offline HTML5/SVG interactive tutorials that explain complex technical systems clearly at multiple depth levels, backed by real project data and verified in a real headless browser.

## Core Design Principles

1. **Zero Fabrication — Ground Everything in Real Project Data**
   - Always inspect the actual source code, configs, metrics, logs, and brand assets first.
   - Extract real datasets into a compact JSON payload (`%%DATA%%`) and real brand/asset thumbnails (`%%LOGO%%`, `%%THUMBS%%`) as base64 data URIs so the final `.html` works offline with zero CDN or network dependencies.
2. **3-Lens Progressive Depth (`data-lens="1|2|3"`)**
   - Every major explanation adapts live via a segmented control in the sticky topbar:
     - **Lens 1 (`🧒` / Intuition):** everyday metaphors, zero jargon.
     - **Lens 2 (`🤓` / Concept):** mental models, tradeoffs, real numbers.
     - **Lens 3 (`🛠️` / Engineer):** exact file paths, formulas, parameters, and edge cases.
3. **Interactive Visual Modules (pick 3–5 that fit the topic)**
   - **Animated SVG Pipeline / Sequence Diagram:** clickable nodes (`tabindex="0"`, `role="button"`), procedural spinning gears, dashed flowing connectors (`stroke-dashoffset`), and animated data packets.
   - **Interactive Formula / Parameter Lab:** real-time sliders + real-world presets + instant visual gauge/traffic-light + live formula readout with substituted numbers.
   - **Real Data Explorer:** interactive SVG scatter plot, timeline, or matrix with filters, search, and a live detail sheet (thumbnail, sparkline, breakdown pills).
   - **Before vs After Evidence Cards:** animated comparative bars toggling between real baseline and post-change measurements.
   - **Signal vs Noise / Pitfalls Summary:** concrete takeaways and rules of thumb backed by actual measurements.
4. **Motion, Control & Accessibility**
   - Animate GPU-composited properties (`transform`, `opacity`, `stroke-dashoffset`) with smooth spring-like easing (`cubic-bezier(0.22, 1, 0.36, 1)`).
   - Provide a global **⏸ Pause / ▶ Resume** button that pauses both CSS/Web Animations (`document.getAnimations()`) and async JS timers (`wait()`), plus active audio.
   - Respect `@media (prefers-reduced-motion: reduce)`.
5. **Sound Design & Narrated "Video Mode" (`🎬`)**
   - Include zero-dependency Web Audio API SFX (clicks, ascending step tones, completion dings) unlocked on first `pointerdown`, with a global mute toggle (`🔊/🔇`).
   - Drive a guided **Video Mode** from a `SCENES[]` array: scrolls each section into view, displays captions, runs the section's interactive animation (`s.run()`), plays narration, and supports **Pause**, **Skip**, and **Escape** to exit.

## Step-by-Step Workflow

### 1. Gather Real Data & Assets
- Read the relevant source files, reports, and specs in the target project.
- Write a small script in a scratch directory to extract a compact JSON dataset (`data.json`) with exact numbers, labels, and identifiers.
- Locate any project logo or visual assets (`.webp`, `.png`, `.svg`) to embed as base64 data URIs.

### 2. Author Modular Source Parts
Split the HTML into three clean files in a scratch directory so edits stay fast and readable:
- `head.html` — `<head>`, CSS design tokens, dark high-contrast palette, responsive grid, 3-lens visibility rules, SVG animation keyframes, Video Mode caption bar, and `prefers-reduced-motion`.
- `body.html` — sticky topbar (logo, title, 3-lens switcher, sound, pause, Video Mode button), hero + KPI cards, and 3–5 interactive `<section>` modules.
- `script.html` — Web Audio SFX engine, SVG builders, interactive lab/explorer logic, `SCENES[]` director, and audio playback.

Use clean build placeholders: `%%LOGO%%`, `%%DATA%%`, `%%THUMBS%%`, `%%VOICE%%`.
For reusable code patterns (CSS, SVG gears, Web Audio, global pause, Video Mode), read [references/patterns.md](./references/patterns.md).

### 3. Generate Voiceovers (Optional — ElevenLabs MCP or Web Speech Fallback)
- If ElevenLabs MCP (`creative_generate_speech`) is available and the user wants natural narration:
  - Keep each scene script concise (~140–190 characters, 6–10 scenes total) to fit free-tier quotas and keep pacing crisp.
  - Check remaining credits (`account_get_usage`) before generating.
  - Call `creative_generate_speech` with `generations_count: 1` in batches of ≤ 10 parallel calls to avoid rate limits.
  - Poll `creative_get_flow_run_status` until `all_completed: true`, map audio URLs strictly by `generation_id` (not array order), download the MP3s, and encode them as `data:audio/mpeg;base64,...` inside `%%VOICE%%`.
- If ElevenLabs is unavailable or out of credits, set `%%VOICE%%` to `[]` — the template automatically falls back to `window.speechSynthesis`.

### 4. Compile & Deliver (Dual Output for Antigravity)
- Combine `head.html` + `body.html` + `script.html`, replacing all `%%...%%` placeholders, and assert no `%%` remains.
- **When running in Antigravity:**
  1. First create the artifact file in `<appDataDir>/brain/<conversation-id>/<name>.html` using `write_file` with `ArtifactMetadata: { UserFacing: true, RequestFeedback: false, Summary: "..." }` so Antigravity registers it as a live rendered web view (not raw HTML source).
  2. Then write the compiled self-contained bundle to **both** that artifact path and the project's docs folder (e.g., `<repo>/docs/<name>.html`).

### 5. Mandatory Playwright Verification
Never deliver an interactive HTML tutorial without testing it in a real browser:
1. Open the compiled `file://` URL in headless Chromium (Playwright) at `1280×900`.
2. Listen for `pageerror` and `console.error` — **must be 0 errors**.
3. Programmatically exercise every interactive module:
   - Switch lenses (`data-lens="3"`).
   - Click animated SVG nodes (pass `{ force: true }` to Playwright clicks on animated SVG elements so moving gears don't trigger stability timeouts).
   - Click lab presets / sliders, explorer data points, and before/after toggles.
4. Capture a `fullPage: true` screenshot and **visually inspect it** (`read_file`) to catch text overlaps, clipping, contrast issues, or broken images. Fix any issues and re-verify before replying.
