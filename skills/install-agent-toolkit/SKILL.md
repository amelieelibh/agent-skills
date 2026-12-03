---
name: install-agent-toolkit
description: Instala, actualiza o verifica Elephant-Goldfish Model (EGM), Astryx y Modern Web Guidance en Codex, VS Code con Copilot, Claude Code, Cursor y Antigravity. Úsala para preparar un equipo o proyecto con alguna de estas herramientas.
---

# Instalar herramientas para agentes

1. Identifica los paquetes, los editores y el alcance solicitados. Una instalación de usuario se reutiliza entre proyectos. Si se pide una instalación de equipo dentro de un repositorio, revisa sus convenciones antes de modificarlo.
2. Comprueba si el editor ya tiene el plugin habilitado o si descubre la skill en una carpeta global. Reutiliza la instalación existente y evita duplicados de marketplace, copias locales y enlaces.
3. Consulta la fuente oficial y la ayuda de la versión instalada si hay diferencias en los comandos. Ejecuta la ruta correspondiente y vuelve a comprobar el registro y los archivos. Distingue instalación, descubrimiento en el editor y prueba de una función. Abre una sesión nueva o recarga el editor si hace falta.

## Elephant-Goldfish Model (EGM)

Instala el paquete completo de `google/elephant-goldfish-model`. Las skills de EGM usan los revisores de `agents/` y los estándares de `resources/document_standards/`. Un instalador que se lleve solamente `skills/` deja incompleto el flujo.

| Entorno | Instalación y comprobación |
| --- | --- |
| Codex CLI | `codex plugin marketplace add google/elephant-goldfish-model` y `codex plugin add egm@egm`. Si la CLI no está en PATH en macOS, comprueba si viene en el paquete de la app. |
| Codex de escritorio | También puedes instalar desde la ficha publicada de EGM en la app. En una sesión nueva, busca `egm-review` en el selector de skills. |
| Claude Code | `claude plugin marketplace add google/elephant-goldfish-model` y `claude plugin install egm@egm --scope user`. Comprueba `claude plugin list`. |
| VS Code con Copilot | Usa **Chat: Install Plugin from Source** con la URL del repositorio o instala el paquete con Copilot CLI y verifica `copilot plugin list`. Cuando la versión lo admita, `copilot plugin install google/elephant-goldfish-model` instala desde el repositorio. VS Code descubre los paquetes de Copilot CLI. Verifica `egm` en **Agent Customizations → Plugins**. |
| Cursor | Busca **egm** de Google en **Customize → Plugins** y elige alcance de usuario. Comprueba el enlace al repositorio oficial y que el panel liste skills y subagentes. Si falta la ficha y se admiten plugins locales, coloca el paquete completo con `.cursor-plugin/` en `~/.cursor/plugins/local/egm` y recarga. Cursor requiere una copia local o un enlace que resuelva dentro de esa carpeta de plugins. |
| Antigravity | `agy plugin install https://github.com/google/elephant-goldfish-model`. En la app también puedes usar `/plugin`. Sin `agy`, sigue la copia manual del paquete en `~/.gemini/config/plugins/egm/` y verifica **Customizations → Installed**. |

Las revisiones Goldfish requieren subagentes con contexto independiente. Antigravity IDE independiente puede detectar las skills, pero la integración oficial documenta que carece de la delegación necesaria. Comprueba las capacidades del editor antes de dar por probado el flujo de revisión.

Fuentes [Compatibilidad e instalación de EGM](https://github.com/google/elephant-goldfish-model/blob/main/docs/harnesses.md), [Ficha de Codex de escritorio](https://chatgpt.com/plugins/plugins_6aeb90f47ec88191a3c107e01d3eb357), [Plugins de VS Code](https://code.visualstudio.com/docs/agent-customization/agent-plugins) y [Plugins de Cursor](https://cursor.com/docs/plugins).

## Astryx

Para disponer de la CLI y su referencia de diseño en cualquier proyecto, comprueba el requisito de Node del paquete `@astryxdesign/cli` y usa el prefijo global existente de npm si es escribible:

```sh
npm install -g @astryxdesign/cli
astryx init --user
astryx --version
astryx doctor
astryx search button --json
```

- Ejecuta el diagnóstico fuera de un proyecto que tenga su propia versión de Astryx. Si el prefijo global requiere permisos de administrador, usa un gestor de versiones de Node o un prefijo de usuario incluido en PATH.
- `astryx init --user` prepara `~/.agents/skills/astryx/SKILL.md` para Codex, Cursor y VS Code con Copilot. También crea el enlace de Claude Code en `~/.claude/skills/astryx`.
- Para Antigravity, si falta la skill, enlaza `~/.gemini/config/skills/astryx` a `~/.agents/skills/astryx` y comprueba que el editor la detecte. Verifica que cada editor pueda ejecutar `astryx` con su PATH.
- Agrega Core, un tema y las dependencias al proyecto solo si se pidió integrar sus componentes. Antes de hacerlo confirma que React y React DOM cumplen el requisito de Core, actualmente React 19 o superior.

Fuentes [Modo global de Astryx](https://astryx.atmeta.com/docs/global) y [Skills globales de Antigravity](https://antigravity.google/docs/customization-discovery/).

## Modern Web Guidance

Para un repositorio, ejecuta el instalador de Chrome desde la raíz y selecciona los editores y el alcance correspondientes en el asistente:

```sh
npx modern-web-guidance@latest install
```

Para usarla entre proyectos, elige alcance de usuario si el asistente lo ofrece o usa la instalación global del editor. Usa una ruta por editor:

| Entorno | Alternativa al asistente |
| --- | --- |
| Codex | `codex plugin marketplace add GoogleChrome/modern-web-guidance` y `codex plugin add modern-web-guidance@googlechrome`. |
| Claude Code | `claude plugin marketplace add GoogleChrome/modern-web-guidance` y `claude plugin install modern-web-guidance@googlechrome --scope user`. Recarga los plugins o inicia otra sesión. |
| VS Code con Copilot | En Copilot CLI, agrega `GoogleChrome/modern-web-guidance` como marketplace e instala `modern-web-guidance@googlechrome`. Confirma el descubrimiento en VS Code. |
| Cursor | Busca **Modern Web Guidance** en el Marketplace de Cursor o selecciona Cursor en el asistente de Chrome. |
| Antigravity | Activa **Modern Web Guidance** desde **Customizations → Build with Google Plugins** o ejecuta `agy plugin install https://github.com/GoogleChrome/modern-web-guidance`. |

Comprueba que `modern-web-guidance` aparezca en el editor o que exista su `SKILL.md` en la ubicación elegida. Como prueba de la CLI, ejecuta `npx modern-web-guidance@latest search "responsive data table"` y comprueba que devuelva resultados. Para instalaciones hechas con el asistente, usa `npx modern-web-guidance@latest update` cuando se solicite actualizar. Para las demás, usa el mecanismo del editor.

Fuente [Instalación de Modern Web Guidance](https://developer.chrome.com/docs/modern-web-guidance/get-started?hl=es-419).
