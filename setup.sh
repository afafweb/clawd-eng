#!/usr/bin/env bash
set -euo pipefail

# clawd-eng setup — interactive first-time configuration
# Generates USER.md, BOOTSTRAP.md, and ~/.openclaw/openclaw.json

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
OPENCLAW_DIR="$HOME/.openclaw"
CONFIG_FILE="$OPENCLAW_DIR/openclaw.json"
USER_YAML="$REPO_DIR/user.yaml"
BASE_DIR="$REPO_DIR/base"
PERSONAS_DIR="$REPO_DIR/personas"

# --- Colors ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

info()  { echo -e "${CYAN}→${NC} $1"; }
ok()    { echo -e "${GREEN}✓${NC} $1"; }
warn()  { echo -e "${YELLOW}!${NC} $1"; }
err()   { echo -e "${RED}✗${NC} $1" >&2; }

# --- Parse Arguments ---
SELECTED_PERSONAS=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --personas)
      SELECTED_PERSONAS="$2"
      shift 2
      ;;
    --help|-h)
      echo "Usage: ./setup.sh [--personas swe,pm,devops,research,ea]"
      echo ""
      echo "Interactive setup for clawd-eng multi-persona OpenClaw configuration."
      echo ""
      echo "Options:"
      echo "  --personas IDS   Only set up specific personas (comma-separated agent IDs)"
      echo "  --help           Show this help"
      exit 0
      ;;
    *)
      err "Unknown option: $1"
      exit 1
      ;;
  esac
done

# --- Helpers ---

# Read a YAML value (simple single-line values only, no dependency on yq)
yaml_read() {
  local file="$1" key="$2"
  grep "^${key}:" "$file" 2>/dev/null | sed "s/^${key}:[[:space:]]*//" | sed 's/^"//' | sed 's/"$//' || echo ""
}

# Read nested YAML value (one level deep)
yaml_read_nested() {
  local file="$1" parent="$2" key="$3"
  awk "/^${parent}:/{found=1} found && /^  ${key}:/{print; exit}" "$file" 2>/dev/null \
    | sed "s/^  ${key}:[[:space:]]*//" | sed 's/^"//' | sed 's/"$//' || echo ""
}

# Prompt with default value
prompt() {
  local var_name="$1" prompt_text="$2" default="$3"
  local input
  if [[ -n "$default" ]]; then
    printf "${BOLD}%s${NC} [${default}]: " "$prompt_text"
  else
    printf "${BOLD}%s${NC}: " "$prompt_text"
  fi
  read -r input
  if [[ -z "$input" ]]; then
    eval "$var_name=\"$default\""
  else
    eval "$var_name=\"$input\""
  fi
}

# Prompt with options
prompt_choice() {
  local var_name="$1" prompt_text="$2" default="$3"
  shift 3
  local options=("$@")
  printf "${BOLD}%s${NC}" "$prompt_text"
  echo ""
  local i=1
  for opt in "${options[@]}"; do
    if [[ "$opt" == "$default" ]]; then
      echo "  ${GREEN}${i})${NC} ${opt} (default)"
    else
      echo "  ${i}) ${opt}"
    fi
    ((i++))
  done
  printf "Choice [${default}]: "
  local input
  read -r input
  if [[ -z "$input" ]]; then
    eval "$var_name=\"$default\""
  elif [[ "$input" =~ ^[0-9]+$ ]] && (( input >= 1 && input <= ${#options[@]} )); then
    eval "$var_name=\"${options[$((input-1))]}\""
  else
    eval "$var_name=\"$input\""
  fi
}

# --- Discover Personas ---
discover_personas() {
  local personas=()
  for dir in "$PERSONAS_DIR"/*/; do
    if [[ -f "${dir}persona.yaml" ]]; then
      personas+=("$(basename "$dir")")
    fi
  done
  echo "${personas[@]}"
}

# Get agent ID from persona directory
get_agent_id() {
  local persona_dir="$1"
  yaml_read "$PERSONAS_DIR/$persona_dir/persona.yaml" "id"
}

# Filter personas by selected IDs
should_include_persona() {
  local persona_dir="$1"
  if [[ -z "$SELECTED_PERSONAS" ]]; then
    return 0  # include all
  fi
  local agent_id
  agent_id="$(get_agent_id "$persona_dir")"
  echo ",$SELECTED_PERSONAS," | grep -q ",$agent_id," && return 0
  return 1
}

# --- Main ---

echo ""
echo -e "${BOLD}🐾 clawd-eng setup${NC}"
echo -e "   Multi-persona OpenClaw configuration"
echo ""

# Load existing user.yaml defaults if present
DEF_NAME="" DEF_TZ="" DEF_LOCALE="" DEF_FORMALITY="" DEF_DETAIL="" DEF_ADDRESS=""
if [[ -f "$USER_YAML" ]]; then
  info "Found existing user.yaml — loading defaults"
  DEF_NAME="$(yaml_read "$USER_YAML" "name")"
  DEF_TZ="$(yaml_read "$USER_YAML" "timezone")"
  DEF_LOCALE="$(yaml_read "$USER_YAML" "locale")"
  DEF_FORMALITY="$(yaml_read_nested "$USER_YAML" "preferences" "formality")"
  DEF_DETAIL="$(yaml_read_nested "$USER_YAML" "preferences" "detail_level")"
  DEF_ADDRESS="$(yaml_read_nested "$USER_YAML" "preferences" "address_as")"
fi

# Step 1: Gather user info
echo -e "${BOLD}Step 1: About you${NC}"
echo ""
prompt USER_NAME "Your name" "$DEF_NAME"
prompt USER_TZ "Timezone" "${DEF_TZ:-UTC}"
prompt USER_LOCALE "Locale" "${DEF_LOCALE:-en}"
echo ""

echo -e "${BOLD}Step 2: Communication preferences${NC}"
echo ""
prompt_choice USER_FORMALITY "Formality level" "${DEF_FORMALITY:-casual}" "casual" "formal"
prompt_choice USER_DETAIL "Detail level" "${DEF_DETAIL:-concise}" "concise" "detailed"
prompt USER_ADDRESS "How should the bot address you?" "${DEF_ADDRESS:-${USER_NAME%% *}}"
echo ""

# Step 2: Write user.yaml
info "Writing user.yaml"
cat > "$USER_YAML" << EOF
name: "${USER_NAME}"
timezone: "${USER_TZ}"
locale: "${USER_LOCALE}"
preferences:
  formality: "${USER_FORMALITY}"
  detail_level: "${USER_DETAIL}"
  address_as: "${USER_ADDRESS}"
EOF
ok "user.yaml saved"

# Step 3: Generate USER.md into persona dirs
info "Generating USER.md for each persona"
TEMPLATE="$(cat "$BASE_DIR/USER.md")"

ALL_PERSONAS=($(discover_personas))
ACTIVE_PERSONAS=()

for persona_dir in "${ALL_PERSONAS[@]}"; do
  if should_include_persona "$persona_dir"; then
    ACTIVE_PERSONAS+=("$persona_dir")
    generated="$TEMPLATE"
    generated="${generated//\[YOUR NAME\]/$USER_NAME}"
    generated="${generated//\[ADDRESS_AS\]/$USER_ADDRESS}"
    generated="${generated//\[TIMEZONE\]/$USER_TZ}"
    generated="${generated//\[LOCALE\]/$USER_LOCALE}"
    generated="${generated//\[FORMALITY\]/$USER_FORMALITY}"
    generated="${generated//\[DETAIL_LEVEL\]/$USER_DETAIL}"
    echo "$generated" > "$PERSONAS_DIR/$persona_dir/USER.md"
    ok "  personas/$persona_dir/USER.md"
  fi
done

# Step 4: Copy BOOTSTRAP.md into persona dirs (skip if already absent/deleted)
info "Copying BOOTSTRAP.md to persona dirs (new workspaces only)"
for persona_dir in "${ACTIVE_PERSONAS[@]}"; do
  target="$PERSONAS_DIR/$persona_dir/BOOTSTRAP.md"
  if [[ ! -f "$target" ]]; then
    cp "$BASE_DIR/BOOTSTRAP.md" "$target"
    ok "  personas/$persona_dir/BOOTSTRAP.md"
  else
    warn "  personas/$persona_dir/BOOTSTRAP.md already exists — skipping"
  fi
done

# Step 5: Ask about model preference
echo ""
echo -e "${BOLD}Step 3: Model preference${NC}"
echo ""
prompt_choice USER_MODEL "Default model" "anthropic/claude-sonnet-4-20250514" \
  "anthropic/claude-sonnet-4-20250514" \
  "anthropic/claude-opus-4-0-20250514" \
  "openai/gpt-4o" \
  "google/gemini-2.5-pro"
echo ""

# Step 6: Generate ~/.openclaw/openclaw.json
info "Generating OpenClaw config"
mkdir -p "$OPENCLAW_DIR"

if [[ -f "$CONFIG_FILE" ]]; then
  warn "Existing config found at $CONFIG_FILE"
  printf "  Overwrite? A backup will be saved. [y/N]: "
  read -r confirm
  if [[ "$confirm" =~ ^[Yy] ]]; then
    backup="$CONFIG_FILE.backup.$(date +%Y%m%d%H%M%S)"
    cp "$CONFIG_FILE" "$backup"
    ok "  Backed up to $backup"
  else
    warn "  Skipping config generation"
    echo ""
    echo -e "${GREEN}${BOLD}Setup complete!${NC} (config unchanged)"
    echo ""
    echo "Your personas are ready in: $PERSONAS_DIR"
    echo "To generate config later, re-run: ./setup.sh"
    exit 0
  fi
fi

# Build agents list
{
  echo "// Generated by clawd-eng setup.sh — $(date +%Y-%m-%d)"
  echo "// Edit freely. Re-running setup.sh will ask before overwriting."
  echo "{"
  echo '  "agents": {'
  echo '    "list": ['

  local_count=0
  total="${#ACTIVE_PERSONAS[@]}"

  for persona_dir in "${ACTIVE_PERSONAS[@]}"; do
    ((local_count++))
    agent_id="$(get_agent_id "$persona_dir")"
    agent_name="$(yaml_read "$PERSONAS_DIR/$persona_dir/persona.yaml" "name")"
    agent_description="$(yaml_read "$PERSONAS_DIR/$persona_dir/persona.yaml" "description")"
    agent_emoji="$(yaml_read_nested "$PERSONAS_DIR/$persona_dir/persona.yaml" "identity" "emoji")"
    agent_theme="$(yaml_read_nested "$PERSONAS_DIR/$persona_dir/persona.yaml" "identity" "theme")"
    tools_profile="$(yaml_read_nested "$PERSONAS_DIR/$persona_dir/persona.yaml" "tools" "profile")"
    heartbeat_every="$(yaml_read_nested "$PERSONAS_DIR/$persona_dir/persona.yaml" "heartbeat" "every")"

    # Use persona.yaml model if set, otherwise default
    persona_model="$(yaml_read_nested "$PERSONAS_DIR/$persona_dir/persona.yaml" "model" "primary")"
    model="${persona_model:-$USER_MODEL}"

    trailing_comma=","
    if (( local_count == total )); then
      trailing_comma=""
    fi

    cat << AGENT
      {
        // ${agent_name} — ${agent_description}
        "id": "${agent_id}",
        "identity": {
          "name": "${agent_name}",
          "emoji": "${agent_emoji}",
          "theme": "${agent_theme}"
        },
        "model": "${model}",
        "workspace": "${PERSONAS_DIR}/${persona_dir}",
        "tools": { "profile": "${tools_profile:-coding}" },
        "heartbeat": { "every": "${heartbeat_every:-30m}" }
      }${trailing_comma}
AGENT
  done

  echo '    ]'
  echo '  },'
  echo ''
  echo '  // Hub is the default entry point — handles persona switching via chat'
  echo '  "defaultAgent": "hub",'
  echo ''
  echo '  // Session management'
  echo '  "session": { "resetAfterHours": 4 },'
  echo ''
  echo '  "bootstrapMaxChars": 20000'
  echo "}"
} > "$CONFIG_FILE"

ok "Config written to $CONFIG_FILE"

# Summary
echo ""
echo -e "${GREEN}${BOLD}Setup complete! Your OpenClaw bot is ready.${NC}"
echo ""
echo "  Personas configured: ${#ACTIVE_PERSONAS[@]}"
for persona_dir in "${ACTIVE_PERSONAS[@]}"; do
  agent_id="$(get_agent_id "$persona_dir")"
  agent_name="$(yaml_read "$PERSONAS_DIR/$persona_dir/persona.yaml" "name")"
  echo -e "    ${CYAN}${agent_id}${NC} → personas/${persona_dir}/ (${agent_name})"
done
echo ""
echo "  Config: $CONFIG_FILE"
echo "  User settings: $USER_YAML"
echo ""
echo "Next steps:"
echo "  • Start OpenClaw — it will pick up the generated config"
echo "  • Each persona runs its BOOTSTRAP.md on first chat"
echo "  • Re-run ./setup.sh anytime to update settings"
echo "  • See README.md for more details"
