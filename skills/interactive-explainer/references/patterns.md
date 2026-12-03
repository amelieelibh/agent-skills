# Reusable Patterns for Interactive Explainers

Copy and adapt these battle-tested building blocks when authoring `head.html`, `body.html`, `script.html`, and the build/verify script.

---

## 1. CSS Theme Tokens, 3-Lens Rules & Reduced Motion (`head.html`)

```css
:root {
  --bg: #080d22; --panel: #10193b; --panel2: #16224e; --line: #263874;
  --text: #eef2ff; --muted: #a5b4e4;
  --accent: #5be7ff; --ok: #3ddc84; --warn: #ffb84d; --bad: #ff5d6c; --gold: #ffd84d;
  --ease: cubic-bezier(0.22, 1, 0.36, 1);
}
* { box-sizing: border-box; }
body { margin: 0; font-family: system-ui, -apple-system, Segoe UI, Roboto, sans-serif; background: var(--bg); color: var(--text); line-height: 1.5; }

/* 3-Lens visibility: Lens 1 = Kid, Lens 2 = Curious, Lens 3 = Engineer */
.l-cur, .l-eng { display: none; }
body[data-lens="2"] .l-cur,
body[data-lens="3"] .l-cur,
body[data-lens="3"] .l-eng { display: block; }

/* Animated SVG flow & gears */
.flow { animation: dash 1.2s linear infinite; }
@keyframes dash { to { stroke-dashoffset: -18; } }
.gear { transform-box: fill-box; transform-origin: center; }
.spin { animation: rot 9s linear infinite; }
.spinr { animation: rot 9s linear infinite reverse; }
@keyframes rot { to { transform: rotate(360deg); } }

/* Video Mode caption bar */
#vbar { display: none; position: fixed; left: 50%; bottom: 18px; transform: translateX(-50%); width: min(860px, 94vw); background: rgba(7, 12, 30, 0.95); border: 2px solid var(--gold); border-radius: 16px; padding: 14px 18px; z-index: 90; box-shadow: 0 18px 50px rgba(0, 0, 0, 0.6); }
body.video #vbar { display: flex; gap: 14px; align-items: center; }

@media (prefers-reduced-motion: reduce) {
  .flow, .spin, .spinr { animation: none !important; }
  * { transition-duration: 0.01ms !important; scroll-behavior: auto !important; }
}
```

---

## 2. Procedural Web Audio SFX & Global Pause (`script.html`)

```js
let PAUSED = false;
const wait = async ms => {
  let t = 0;
  while (t < ms) { await new Promise(r => setTimeout(r, 40)); if (!PAUSED) t += 40; }
};

const AU = {
  ctx: null, on: true, master: null,
  ensure() {
    if (!this.ctx) {
      const C = window.AudioContext || window.webkitAudioContext;
      if (!C) return null;
      this.ctx = new C();
      this.master = this.ctx.createGain();
      this.master.gain.value = 0.5;
      this.master.connect(this.ctx.destination);
    }
    if (this.ctx.state === "suspended") this.ctx.resume();
    return this.ctx;
  },
  tone(f, d = 0.13, type = "sine", v = 0.15, f2 = null, delay = 0) {
    if (!this.on || !this.ctx) return;
    const c = this.ctx, t = c.currentTime + delay;
    const o = c.createOscillator(), g = c.createGain();
    o.type = type; o.frequency.setValueAtTime(f, t);
    if (f2) o.frequency.exponentialRampToValueAtTime(f2, t + d);
    g.gain.setValueAtTime(0.0001, t);
    g.gain.exponentialRampToValueAtTime(v, t + 0.012);
    g.gain.exponentialRampToValueAtTime(0.0001, t + d);
    o.connect(g).connect(this.master);
    o.start(t); o.stop(t + d + 0.04);
  }
};
const SFX = {
  click: () => AU.tone(680, 0.05, "square", 0.05),
  step: i => AU.tone(380 + i * 85, 0.14, "triangle", 0.14, 500 + i * 85),
  ding: () => { AU.tone(880, 0.25, "sine", 0.14); AU.tone(1320, 0.32, "sine", 0.08, null, 0.06); }
};
document.addEventListener("pointerdown", () => AU.ensure(), { once: true });

let curAudio = null, pausedAnims = [];
function setPaused(p) {
  PAUSED = p;
  if (p) {
    pausedAnims = document.getAnimations().filter(a => a.playState === "running");
    pausedAnims.forEach(a => a.pause());
  } else {
    pausedAnims.forEach(a => { try { a.play(); } catch {} });
    pausedAnims = [];
  }
  if (curAudio) p ? curAudio.pause() : curAudio.play().catch(() => {});
  if ("speechSynthesis" in window) p ? speechSynthesis.pause() : speechSynthesis.resume();
}
```

---

## 3. Procedural SVG Gear Generator (`script.html`)

```js
function gearPath(R, teeth = 8) {
  const r = R * 0.74;
  let d = "";
  for (let i = 0; i < teeth * 4; i++) {
    const a = (i / (teeth * 4)) * Math.PI * 2;
    const rr = (i % 4 < 2) ? R : r;
    d += (i ? "L" : "M") + (Math.cos(a) * rr).toFixed(2) + " " + (Math.sin(a) * rr).toFixed(2);
  }
  const h = R * 0.3;
  return d + `Z M${h} 0 A${h} ${h} 0 1 0 ${-h} 0 A${h} ${h} 0 1 0 ${h} 0Z`;
}
```

---

## 4. Video Mode Director + ElevenLabs / Web Speech Audio (`script.html`)

```js
const VOICE = %%VOICE%%; // Array of "data:audio/mpeg;base64,..." or []
let vid = { on: false, skip: null };

function stopAudio() {
  if (curAudio) { try { curAudio.pause(); curAudio.currentTime = 0; } catch {} curAudio = null; }
}

function speak(text, idx, lang = "es-MX") {
  return new Promise(res => {
    const est = Math.max(2500, text.split(/\s+/).length * 360);
    let done = false;
    const fin = () => { if (!done) { done = true; res(); } };
    stopAudio();
    if (!AU.on) { wait(est).then(fin); return; }
    if (VOICE && VOICE[idx]) {
      const a = new Audio(VOICE[idx]); curAudio = a;
      a.onended = () => { if (curAudio === a) curAudio = null; fin(); };
      a.onerror = () => { if (curAudio === a) curAudio = null; wait(est).then(fin); };
      a.play().catch(() => { if (curAudio === a) curAudio = null; wait(est).then(fin); });
      return;
    }
    if (!("speechSynthesis" in window)) { wait(est).then(fin); return; }
    speechSynthesis.cancel();
    const u = new SpeechSynthesisUtterance(text);
    u.lang = lang; u.rate = 1.03;
    u.onend = fin; u.onerror = () => wait(est).then(fin);
    speechSynthesis.speak(u);
    setTimeout(fin, est * 2.5 + 4000);
  });
}

async function startVideo(SCENES) {
  if (vid.on) return;
  vid.on = true; AU.ensure(); document.body.classList.add("video");
  if (PAUSED) setPaused(false);
  for (let i = 0; i < SCENES.length; i++) {
    if (!vid.on) break;
    const s = SCENES[i];
    document.querySelector(s.to).scrollIntoView({ block: "center" });
    document.querySelector("#captions").textContent = s.say;
    await wait(500);
    const skipP = new Promise(r => vid.skip = r);
    await Promise.race([
      Promise.all([speak(s.say, i), s.run ? Promise.resolve(s.run()) : null]),
      skipP
    ]);
    stopAudio();
    if ("speechSynthesis" in window) speechSynthesis.cancel();
    await wait(450);
  }
  stopVideo();
}
```

---

## 5. Playwright Smoke Test & Screenshot Verification

```js
const { chromium } = require("playwright");
(async () => {
  const b = await chromium.launch();
  const page = await b.newPage({ viewport: { width: 1280, height: 900 } });
  const errs = [];
  page.on("pageerror", e => errs.push("pageerror: " + e.message));
  page.on("console", m => { if (m.type() === "error") errs.push("console: " + m.text()); });

  await page.goto("file:///ABSOLUTE/PATH/TO/tutorial.html", { waitUntil: "load" });
  await page.waitForTimeout(300);

  // Exercise interactive controls (use { force: true } on animated SVG elements)
  await page.click('.seg button[data-lens="3"]');
  await page.click("#pn-1", { force: true });
  await page.screenshot({ path: "/tmp/explainer_full.png", fullPage: true });

  await b.close();
  if (errs.length) { console.error(errs); process.exit(1); }
})();
```
