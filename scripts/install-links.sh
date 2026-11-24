#!/usr/bin/env bash
set -euo pipefail

KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_SRC="$KIT_ROOT/skills"
KIT_NAME="engineering-sop-kit"

TOOL="all"
MODE="both"
DRY_RUN="false"
FORCE="false"

usage() {
  cat <<'EOF'
Usage: install-links.sh [options]

Options:
  --tool <antigravity|claude|codex|cursor|all>  Target AI coding tool(s) (default: all)
  --mode <skills|plugin|both>                   Install mode (default: both — cross-tool skills + AGY plugin + Claude global @import)
  --dry-run                                     Print planned operations without modifying disk
  --force                                       Replace existing symlinks pointing elsewhere
  -h, --help                                    Show this help message

Notes:
  * '--mode skills' links open-standard SKILL.md directories to all 4 tools.
  * '--mode both' (default) also enables global always-on SOP routing:
      - Antigravity: links plugin directory under ~/.gemini/config/plugins/
      - Claude Code: ensures ~/.claude/CLAUDE.md imports @<kit_root>/rules/AGENTS.md (backs up existing non-empty file)
  * Test/use whole plugin directory explicitly in Claude Code via:
      claude --plugin-dir "<kit_root>"
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --tool)
      TOOL="${2:-}"
      shift 2
      ;;
    --mode)
      MODE="${2:-}"
      shift 2
      ;;
    --dry-run)
      DRY_RUN="true"
      shift
      ;;
    --force)
      FORCE="true"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

case "$TOOL" in
  antigravity|claude|codex|cursor|all) ;;
  *) echo "Invalid --tool: $TOOL" >&2; exit 2 ;;
esac

case "$MODE" in
  skills|plugin|both) ;;
  *) echo "Invalid --mode: $MODE" >&2; exit 2 ;;
esac

LINKED=0
SKIPPED=0

link_one() {
  local src="$1"
  local dest="$2"
  local parent
  parent="$(dirname "$dest")"

  if [[ -L "$dest" ]]; then
    local current
    current="$(readlink "$dest")"
    if [[ "$current" == "$src" ]]; then
      echo "ok(same): $dest -> $src"
      SKIPPED=$((SKIPPED + 1))
      return 0
    fi
    if [[ "$FORCE" != "true" ]]; then
      echo "skip(exists symlink -> $current): $dest"
      SKIPPED=$((SKIPPED + 1))
      return 0
    fi
  elif [[ -e "$dest" ]]; then
    echo "skip(exists non-symlink): $dest"
    SKIPPED=$((SKIPPED + 1))
    return 0
  fi

  if [[ "$DRY_RUN" == "true" ]]; then
    echo "[dry-run] ln -sfn \"$src\" \"$dest\""
  else
    mkdir -p "$parent"
    ln -sfn "$src" "$dest"
    echo "link: $dest -> $src"
  fi
  LINKED=$((LINKED + 1))
}

install_skills_to() {
  local dest_root="$1"
  for skill_dir in "$SKILLS_SRC"/*; do
    [[ -d "$skill_dir" ]] || continue
    local skill_name
    skill_name="$(basename "$skill_dir")"
    link_one "$skill_dir" "$dest_root/$skill_name"
  done
}

ensure_claude_global_import() {
  local target="$1"
  local import_line="@${KIT_ROOT}/rules/AGENTS.md"
  local parent
  parent="$(dirname "$target")"

  if [[ -f "$target" ]] && grep -Fqx "$import_line" "$target"; then
    echo "ok(same): $target imports $import_line"
    SKIPPED=$((SKIPPED + 1))
    return 0
  fi

  if [[ "$DRY_RUN" == "true" ]]; then
    if [[ -s "$target" ]]; then
      echo "[dry-run] backup $target and append $import_line"
    else
      echo "[dry-run] write $import_line -> $target"
    fi
    LINKED=$((LINKED + 1))
    return 0
  fi

  mkdir -p "$parent"
  if [[ -s "$target" ]]; then
    local bak
    bak="${target}.bak.$(date +%Y%m%d-%H%M%S)"
    cp "$target" "$bak"
    echo "backup: $target -> $bak"
    printf '\n%s\n' "$import_line" >> "$target"
  else
    printf '%s\n' "$import_line" > "$target"
  fi
  echo "link(import): $target <- $import_line"
  LINKED=$((LINKED + 1))
}

install_for_tool() {
  local t="$1"
  case "$t" in
    antigravity)
      local agy_base="$HOME/.gemini/config"
      if [[ "$MODE" == "skills" || "$MODE" == "both" ]]; then
        install_skills_to "$agy_base/skills"
      fi
      if [[ "$MODE" == "plugin" || "$MODE" == "both" ]]; then
        link_one "$KIT_ROOT" "$agy_base/plugins/$KIT_NAME"
      fi
      ;;
    claude)
      local claude_base="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
      if [[ "$MODE" == "skills" || "$MODE" == "both" ]]; then
        install_skills_to "$claude_base/skills"
      fi
      if [[ "$MODE" == "plugin" || "$MODE" == "both" ]]; then
        ensure_claude_global_import "$claude_base/CLAUDE.md"
        echo "note(claude-plugin): Load whole plugin directory optionally via: claude --plugin-dir \"$KIT_ROOT\""
      fi
      ;;
    codex)
      local codex_base="${CODEX_HOME:-$HOME/.codex}"
      if [[ "$MODE" == "skills" || "$MODE" == "both" ]]; then
        install_skills_to "$codex_base/skills"
      fi
      if [[ "$MODE" == "plugin" || "$MODE" == "both" ]]; then
        echo "note(codex-plugin): Open-standard skills linked to $codex_base/skills; .codex-plugin/plugin.json resides at $KIT_ROOT"
      fi
      ;;
    cursor)
      local cursor_base="$HOME/.cursor"
      if [[ "$MODE" == "skills" || "$MODE" == "both" ]]; then
        install_skills_to "$cursor_base/skills"
      fi
      if [[ "$MODE" == "plugin" || "$MODE" == "both" ]]; then
        echo "note(cursor-plugin): Open-standard skills linked to $cursor_base/skills; .cursor-plugin/plugin.json resides at $KIT_ROOT"
      fi
      ;;
  esac
}

if [[ "$TOOL" == "all" ]]; then
  for t in antigravity claude codex cursor; do
    install_for_tool "$t"
  done
else
  install_for_tool "$TOOL"
fi

echo "Done (dry_run=$DRY_RUN mode=$MODE). linked=$LINKED skipped=$SKIPPED"
