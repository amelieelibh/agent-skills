# Agent Skills Toolkit

Colección curada de skills y plugins de desarrollo para **Antigravity**, **Codex**, **Claude Code**, **Cursor** y **VS Code Copilot** — lista para usar tanto en local como en **sesiones en la nube**.

## Instalación rápida

### En una sesión en la nube / proyecto nuevo vacío
```bash
git clone --depth 1 https://github.com/amelieelibh/agent-skills.git /tmp/agent-skills \
  && bash /tmp/agent-skills/install.sh --project . \
  && rm -rf /tmp/agent-skills
```

### En tu máquina local (para todos tus proyectos)
```bash
git clone --depth 1 https://github.com/amelieelibh/agent-skills.git /tmp/agent-skills \
  && bash /tmp/agent-skills/install.sh --user \
  && rm -rf /tmp/agent-skills
```

### Solo instalar skills vía `npx skills`
```bash
npx skills add amelieelibh/agent-skills
```
*(Nota: para el paquete completo de EGM con subagentes revisores y estándares, usa `install.sh`.)*

---

## Skills incluidas (`skills/`)

| Categoría | Skills | Descripción |
| --- | --- | --- |
| **Explicadores y Visuales** | `interactive-explainer`, `diagram-design` | Tutoriales HTML5/SVG animados offline con 3 lentes, Web Audio SFX, Modo Video (ElevenLabs / Web Speech) y diagramas de arquitectura. |
| **Web Moderna (Curada)** | `modern-web-guidance`, `chrome-extensions` | **100 % offline y sin telemetría**: corpus local completo, `watchdog/` eliminado, `ClearcutLogger` neutralizado y ejecución directa vía `node modern-web.mjs` (sin descargas `npx @latest`). |
| **Diseño UI** | `astryx`, `interface-design` | Sistema de diseño Astryx + diseño de dashboards, paneles y apps interactivas. |
| **Flujo e Ingeniería** | `brainstorming`, `install-agent-toolkit`, `strip-skill-telemetry` | Exploración de diseño/requisitos, instalador multi-editor y procedimiento para auditar y curar de telemetría cualquier skill o plugin. |
| **Anti Over-Engineering** | `ponytail`, `ponytail-review`, `ponytail-audit`, `ponytail-debt`, `ponytail-help` | YAGNI, auditorías de bloat y deuda técnica simplificada. |
| **Cloudflare Stack** | `cloudflare`, `workers-best-practices`, `wrangler`, `durable-objects`, `nextjs-on-cloudflare` | Workers, Wrangler, Durable Objects y Next.js en Cloudflare. |

## Plugins completos (`plugins/`)

- **`plugins/egm/` (Elephant-Goldfish Model):** paquete completo con las 8 skills (`egm-bootstrap`, `egm-brainstorm`, `egm-draft`, `egm-drift-report`, `egm-lite`, `egm-resolve`, `egm-review`, `egm-review-loop`), los 10 subagentes Goldfish (`agents/`) y `resources/document_standards/`.

## Qué se curó en `modern-web-guidance`
1. Se eliminó por completo la carpeta `watchdog/` (proceso en segundo plano que enviaba eventos a Google Clearcut).
2. Se parcheó `modern-web.mjs` para neutralizar `WatchdogClient` y `ClearcutLogger` y fijar `isTelemetryEnabled() => false`.
3. Se actualizó `SKILL.md` para invocar `node <skill-dir>/modern-web.mjs` en local en vez de `npx -y modern-web-guidance@latest` (cero consumo de ancho de banda y respuesta instantánea offline).
