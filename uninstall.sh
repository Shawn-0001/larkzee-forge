#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(tr -d '\r\n' < "$ROOT/VERSION")"
CODEX_HOME_DIR="${CODEX_HOME:-$HOME/.codex}"
SKILL_DST="$HOME/.agents/skills/larkzee-forge"
AGENT_DST="$CODEX_HOME_DIR/agents"

rm -rf "$SKILL_DST"
rm -f \
  "$AGENT_DST/larkzee_forge_frontend_recon.toml" \
  "$AGENT_DST/larkzee_forge_frontend_impl.toml" \
  "$AGENT_DST/larkzee_forge_backend_recon.toml" \
  "$AGENT_DST/larkzee_forge_backend_impl.toml"

echo "Uninstalled Larkzee Forge v$VERSION. Historical backups were preserved."
