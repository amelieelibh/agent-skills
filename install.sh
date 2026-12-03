#!/usr/bin/env bash
set -euo pipefail

# Installs all curated skills + full EGM plugin into either:
#   --project [dir]  (default: current dir -> <dir>/.agents/)
#   --user           (~/.agents/skills/ + ~/.gemini/config/plugins/egm/)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="${1:---project}"
TARGET_DIR="${2:-$(pwd)}"

if [ "$MODE" = "--user" ]; then
  SKILLS_DST="$HOME/.agents/skills"
  EGM_DST="$HOME/.gemini/config/plugins/egm"
  mkdir -p "$SKILLS_DST" "$(dirname "$EGM_DST")"
  cp -R "$SCRIPT_DIR/skills/." "$SKILLS_DST/"
  rm -rf "$EGM_DST"
  cp -R "$SCRIPT_DIR/plugins/egm" "$EGM_DST"
  echo "✓ Installed $(ls -1 "$SCRIPT_DIR/skills" | wc -l | tr -d ' ') skills -> $SKILLS_DST"
  echo "✓ Installed full EGM plugin (skills + agents + resources) -> $EGM_DST"
elif [ "$MODE" = "--project" ]; then
  SKILLS_DST="$TARGET_DIR/.agents/skills"
  AGENTS_DST="$TARGET_DIR/.agents/agents"
  mkdir -p "$SKILLS_DST" "$AGENTS_DST"
  cp -R "$SCRIPT_DIR/skills/." "$SKILLS_DST/"
  cp -R "$SCRIPT_DIR/plugins/egm/skills/." "$SKILLS_DST/"
  cp -R "$SCRIPT_DIR/plugins/egm/agents/." "$AGENTS_DST/"
  cp -R "$SCRIPT_DIR/plugins/egm/resources" "$TARGET_DIR/.agents/egm-resources"
  echo "✓ Installed all skills (including EGM) -> $SKILLS_DST"
  echo "✓ Installed EGM reviewer subagents -> $AGENTS_DST"
else
  echo "Usage: $0 [--project [target_dir] | --user]" >&2
  exit 1
fi
