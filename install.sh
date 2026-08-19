#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(tr -d '\r\n' < "$ROOT/VERSION")"
CODEX_HOME_DIR="${CODEX_HOME:-$HOME/.codex}"
SKILL_DST="$HOME/.agents/skills/larkzee-forge"
AGENT_DST="$CODEX_HOME_DIR/agents"
BACKUP_ROOT="$CODEX_HOME_DIR/backups/larkzee-forge/$(date +%Y%m%d-%H%M%S)"
BACKUP_USED=0

NEW_AGENT_FILES=(
  "larkzee_forge_frontend_recon.toml"
  "larkzee_forge_frontend_impl.toml"
  "larkzee_forge_backend_recon.toml"
  "larkzee_forge_backend_impl.toml"
)

LEGACY_AGENT_FILES=(
  "sol_luna_frontend_recon.toml"
  "sol_luna_frontend_impl.toml"
  "sol_luna_backend_recon.toml"
  "sol_luna_backend_impl.toml"
)

backup_path() {
  local src="$1"
  local rel="$2"
  if [[ -e "$src" ]]; then
    mkdir -p "$(dirname "$BACKUP_ROOT/$rel")"
    cp -a "$src" "$BACKUP_ROOT/$rel"
    BACKUP_USED=1
  fi
}

is_legacy_namespaced_agent() {
  local file="$1"
  [[ -f "$file" ]] || return 1
  grep -Fq "# Managed by sol-luna-dev-team" "$file"
}

is_legacy_v12_agent() {
  local file="$1"
  local role="$2"
  [[ -f "$file" ]] || return 1
  grep -Fq "name = \"luna_${role}\"" "$file" &&
    grep -Fq "You are the ${role} specialist on a team led by the parent GPT-5.6 Sol." "$file"
}

mkdir -p "$AGENT_DST" "$(dirname "$SKILL_DST")"

# Back up and replace Larkzee Forge files.
backup_path "$SKILL_DST" "current/skill"
rm -rf "$SKILL_DST"
mkdir -p "$SKILL_DST"
cp -a "$ROOT/skill/." "$SKILL_DST/"

for name in "${NEW_AGENT_FILES[@]}"; do
  backup_path "$AGENT_DST/$name" "current/agents/$name"
  cp "$ROOT/agents/$name" "$AGENT_DST/$name"
done

# Migrate the earlier Sol + Luna package only when its known markers match.
LEGACY_SKILL="$HOME/.agents/skills/sol-luna-dev-team"
if [[ -f "$LEGACY_SKILL/SKILL.md" ]] && grep -Fq "name: sol-luna-dev-team" "$LEGACY_SKILL/SKILL.md"; then
  backup_path "$LEGACY_SKILL" "legacy/sol-luna-dev-team-skill"
  rm -rf "$LEGACY_SKILL"
fi

for name in "${LEGACY_AGENT_FILES[@]}"; do
  legacy="$AGENT_DST/$name"
  if is_legacy_namespaced_agent "$legacy"; then
    backup_path "$legacy" "legacy/agents/$name"
    rm -f "$legacy"
  fi
done

for role in frontend backend; do
  legacy="$AGENT_DST/luna_${role}.toml"
  if is_legacy_v12_agent "$legacy" "$role"; then
    backup_path "$legacy" "legacy/agents/luna_${role}.toml"
    rm -f "$legacy"
  fi
done

# Verify installation.
test -f "$SKILL_DST/SKILL.md"
test -f "$SKILL_DST/agents/openai.yaml"
test -f "$SKILL_DST/references/RISK_GUIDE.md"
test -f "$SKILL_DST/references/POST_RUN_REVIEW_PROMPT.md"
for name in "${NEW_AGENT_FILES[@]}"; do
  test -f "$AGENT_DST/$name"
done

echo
echo "Installed Larkzee Forge v$VERSION."
echo "Skill:  $SKILL_DST"
echo "Agents: $AGENT_DST"
if [[ "$BACKUP_USED" -eq 1 ]]; then
  echo "Backup: $BACKUP_ROOT"
fi
echo
echo "Restart Codex and run /skills to verify larkzee-forge."
