#!/bin/bash
# dat-devkit install script
# Usage: ./install.sh <language...> [/path/to/project] [--target claude|codex|gemini|hermes] [--with <plugin>]... [--dry-run]
#
# Targets:
#   claude  (default) — .claude/ with rules, hooks, skills, agents, bin
#   codex             — .codex/  with AGENTS.md + skill directories
#   gemini            — .gemini/ with GEMINI.md + skill directories
#   hermes            — .hermes/ with rules, agents, workflows, config,
#                       AGENTS.md at repo root, and real git hooks symlinked
#                       into .git/hooks/ (pre-commit, commit-msg, pre-push)
#
# Multiple languages are supported for polyglot projects:
#   ./install.sh typescript python /path/to/project
#
# Optional plugins (GitHub-native by default — plugins are opt-in extras):
#   ./install.sh typescript --with gitlab
#   ./install.sh python --with notion-prd
#   ./install.sh typescript python --with gitlab --with notion-prd
#
# Examples:
#   ./install.sh typescript                          # Claude target, current dir
#   ./install.sh python /path/to/project             # Claude target, explicit path
#   ./install.sh typescript python                   # both languages, current dir
#   ./install.sh typescript --target codex           # Codex target, current dir
#   ./install.sh typescript --with gitlab            # + GitLab MR plugin
#   ./install.sh typescript python --target gemini --dry-run

set -e

# ── Parse arguments ──────────────────────────────────────────────────────────

LANGUAGES=()
PLUGINS=()
SUPPORTED_LANGUAGES="typescript python"
PROJECT="."
TARGET="claude"
DRY_RUN=false

while [ $# -gt 0 ]; do
  case "$1" in
    --target)
      TARGET="${2:-}"
      shift 2
      ;;
    --with)
      PLUGINS+=("${2:-}")
      shift 2
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --help|-h)
      echo "Usage: ./install.sh <language...> [/path/to/project] [--target claude|codex|gemini|hermes] [--with <plugin>]... [--dry-run]"
      echo ""
      echo "Languages: typescript, python (can specify multiple)"
      echo "Targets:   claude (default), codex, gemini, hermes"
      echo "Plugins:   gitlab, notion-prd (opt-in via --with, repeatable; claude target only)"
      echo ""
      echo "Options:"
      echo "  --target <name>   Target tool (default: claude)"
      echo "  --with <plugin>   Install an optional plugin (repeatable; claude target only)"
      echo "  --dry-run         Preview what would be installed without writing"
      echo "  --help            Show this help"
      echo ""
      echo "Examples:"
      echo "  ./install.sh typescript                    # single language"
      echo "  ./install.sh typescript python              # polyglot project"
      echo "  ./install.sh typescript python --target codex"
      echo "  ./install.sh typescript --target hermes     # Hermes Agent harness"
      echo "  ./install.sh typescript --with gitlab       # + GitLab MR plugin"
      echo "  ./install.sh python --with notion-prd       # + Notion PRD plugin"
      exit 0
      ;;
    -*)
      echo "Unknown option: $1"
      exit 1
      ;;
    *)
      # Check if it's a known language or a project path
      if echo "$SUPPORTED_LANGUAGES" | grep -qw "$1"; then
        LANGUAGES+=("$1")
      elif [ -d "$1" ]; then
        PROJECT="$1"
      else
        echo "Unknown argument: $1 (not a supported language or existing directory)"
        echo "Supported languages: $SUPPORTED_LANGUAGES"
        exit 1
      fi
      shift
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ ${#LANGUAGES[@]} -eq 0 ]; then
  echo "Usage: ./install.sh <language...> [/path/to/project] [--target claude|codex|gemini|hermes] [--with <plugin>]... [--dry-run]"
  echo "Languages: typescript, python"
  echo "Multiple languages supported: ./install.sh typescript python"
  echo "Supported targets: claude (default), codex, gemini, hermes"
  echo "Optional plugins:  --with gitlab, --with notion-prd  (claude target only)"
  exit 1
fi

if [ "$TARGET" != "claude" ] && [ "$TARGET" != "codex" ] && [ "$TARGET" != "gemini" ] && [ "$TARGET" != "hermes" ]; then
  echo "Unknown target: $TARGET. Supported: claude, codex, gemini, hermes"
  exit 1
fi

if [ ${#PLUGINS[@]} -gt 0 ] && [ "$TARGET" != "claude" ]; then
  echo "Plugins (--with) are only supported for the 'claude' target." >&2
  echo "  Requested target: $TARGET" >&2
  echo "  Requested plugins: $(IFS=', '; echo "${PLUGINS[*]}")" >&2
  exit 1
fi

if [ ! -d "$PROJECT" ]; then
  echo "Project directory not found: $PROJECT"
  exit 1
fi

# Validate any requested plugins up front so we fail fast before writing anything.
for plugin in "${PLUGINS[@]}"; do
  if [ ! -f "$SCRIPT_DIR/plugins/$plugin/plugin.json" ]; then
    echo "Unknown plugin: $plugin (no plugins/$plugin/plugin.json found)"
    echo "Available plugins:"
    for p in "$SCRIPT_DIR/plugins/"*/plugin.json; do
      [ -f "$p" ] && echo "  $(basename "$(dirname "$p")")"
    done
    exit 1
  fi
done

LANG_LABEL=$(IFS='+'; echo "${LANGUAGES[*]}")

# ── Helpers ──────────────────────────────────────────────────────────────────

run_or_preview() {
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] $1"
  else
    eval "$2"
  fi
}

# Concatenate all rule files (common + all language-specific) into a single
# markdown document for Codex/Gemini targets. Language-specific files override
# common files with the same name. When multiple languages provide the same
# file, both are included with a language header.
build_rules_bundle() {
  local common_dir="$SCRIPT_DIR/harness/common/rules"
  local -a overridden_basenames=()

  # Collect basenames that any language overrides
  for lang in "${LANGUAGES[@]}"; do
    local lang_dir="$SCRIPT_DIR/harness/$lang/rules"
    if [ -d "$lang_dir" ]; then
      for f in "$lang_dir"/*.md; do
        [ -f "$f" ] || continue
        overridden_basenames+=("$(basename "$f")")
      done
    fi
  done

  # Emit common rules (note those overridden by language-specific)
  for f in "$common_dir"/*.md; do
    [ -f "$f" ] || continue
    local bn
    bn="$(basename "$f")"
    local is_overridden=false
    for ob in "${overridden_basenames[@]}"; do
      [ "$bn" = "$ob" ] && is_overridden=true && break
    done
    echo ""
    if [ "$is_overridden" = true ]; then
      echo "<!-- common/$bn — overridden by language-specific versions below -->"
    fi
    cat "$f"
    echo ""
  done

  # Emit language-specific rules with headers
  for lang in "${LANGUAGES[@]}"; do
    local lang_dir="$SCRIPT_DIR/harness/$lang/rules"
    [ -d "$lang_dir" ] || continue
    for f in "$lang_dir"/*.md; do
      [ -f "$f" ] || continue
      echo ""
      echo "<!-- $lang-specific: $(basename "$f") -->"
      cat "$f"
      echo ""
    done
  done
}

# Install codex skills into the Codex target. Core skills come from
# harness/codex/skills/; optional plugins contribute from
# plugins/<name>/skills-codex/. The directory layout is just "<skill>/SKILL.md"
# so a project that points Codex at .codex/ picks them up automatically.
install_codex_skills() {
  local dest="$PROJECT/.codex"
  [ -d "$SCRIPT_DIR/harness/codex/skills" ] || return 0

  # Shared reference docs (github-access, context-doc) live beside skills and
  # are linked from SKILL.md bodies as ../_shared/<file>.
  if [ -d "$SCRIPT_DIR/harness/codex/_shared" ]; then
    run_or_preview "cp -r harness/codex/_shared -> .codex/_shared/" \
      "mkdir -p \"$dest/_shared\" && cp -r \"$SCRIPT_DIR/harness/codex/_shared/\"* \"$dest/_shared/\""
  fi

  for s in "$SCRIPT_DIR/harness/codex/skills/"*; do
    [ -d "$s" ] || continue
    local name
    name="$(basename "$s")"
    run_or_preview "cp -r harness/codex/skills/$name -> .codex/$name/" \
      "mkdir -p \"$dest/$name\" && cp -r \"$SCRIPT_DIR/harness/codex/skills/$name/\"* \"$dest/$name/\""
  done

  for plugin in "${PLUGINS[@]}"; do
    local psrc="$SCRIPT_DIR/plugins/$plugin/skills-codex"
    [ -d "$psrc" ] || continue
    for s in "$psrc/"*; do
      [ -d "$s" ] || continue
      local name
      name="$(basename "$s")"
      run_or_preview "cp -r plugins/$plugin/skills-codex/$name -> .codex/$name/" \
        "mkdir -p \"$dest/$name\" && cp -r \"$psrc/$name/\"* \"$dest/$name/\""
    done
  done
}

# Install codex-format skills into the Gemini target. Skills live under
# .gemini/<name>/SKILL.md and are picked up by the Gemini CLI in the same
# way Codex picks them up from .codex/.
install_gemini_skills() {
  local dest="$PROJECT/.gemini"
  [ -d "$SCRIPT_DIR/harness/codex/skills" ] || return 0

  # Shared reference docs (github-access, context-doc) live beside skills and
  # are linked from SKILL.md bodies as ../_shared/<file>.
  if [ -d "$SCRIPT_DIR/harness/codex/_shared" ]; then
    run_or_preview "cp -r harness/codex/_shared -> .gemini/_shared/" \
      "mkdir -p \"$dest/_shared\" && cp -r \"$SCRIPT_DIR/harness/codex/_shared/\"* \"$dest/_shared/\""
  fi

  for s in "$SCRIPT_DIR/harness/codex/skills/"*; do
    [ -d "$s" ] || continue
    local name
    name="$(basename "$s")"
    run_or_preview "cp -r harness/codex/skills/$name -> .gemini/$name/" \
      "mkdir -p \"$dest/$name\" && cp -r \"$SCRIPT_DIR/harness/codex/skills/$name/\"* \"$dest/$name/\""
  done

  for plugin in "${PLUGINS[@]}"; do
    local psrc="$SCRIPT_DIR/plugins/$plugin/skills-codex"
    [ -d "$psrc" ] || continue
    for s in "$psrc/"*; do
      [ -d "$s" ] || continue
      local name
      name="$(basename "$s")"
      run_or_preview "cp -r plugins/$plugin/skills-codex/$name -> .gemini/$name/" \
        "mkdir -p \"$dest/$name\" && cp -r \"$psrc/$name/\"* \"$dest/$name/\""
    done
  done
}

# Install opt-in plugins into the Claude target. Each plugin contributes any of
# skills/, rules/, hooks/ and declares external prerequisites in `requires`.
install_plugins() {
  [ ${#PLUGINS[@]} -eq 0 ] && return 0

  for plugin in "${PLUGINS[@]}"; do
    local pdir="$SCRIPT_DIR/plugins/$plugin"
    echo "-> Plugin: $plugin..."

    if [ -d "$pdir/skills" ]; then
      run_or_preview "cp -r plugins/$plugin/skills/* -> .claude/skills/" \
        "cp -r \"$pdir/skills/\"* \"$PROJECT/.claude/skills/\""
    fi
    if [ -d "$pdir/rules" ]; then
      run_or_preview "cp plugins/$plugin/rules/* -> .claude/rules/" \
        "cp \"$pdir/rules/\"*.md \"$PROJECT/.claude/rules/\" 2>/dev/null || true"
    fi
    if [ -d "$pdir/hooks" ]; then
      for src in "$pdir/hooks/"*.sh; do
        [ -f "$src" ] || continue
        run_or_preview "cp $(basename "$src") -> .claude/hooks/" \
          "cp \"$src\" \"$PROJECT/.claude/hooks/\" && chmod +x \"$PROJECT/.claude/hooks/$(basename "$src")\""
      done
      # Merge plugin hooks-extend.json into settings.json if present
      local pextend="$pdir/hooks/hooks-extend.json"
      if [ -f "$pextend" ] && command -v jq >/dev/null 2>&1; then
        run_or_preview "merge $plugin hook entries into settings.json" \
          "jq -s '.[0].hooks as \$base | .[1].hooks as \$ext |
            .[0] | .hooks = (\$base | to_entries | map(
              .key as \$k | .value as \$v |
              if (\$ext | has(\$k)) then .value = \$v + \$ext[\$k] else . end
            ) | from_entries)
          ' \"$PROJECT/.claude/settings.json\" \"$pextend\" > \"$PROJECT/.claude/settings.json.tmp\" && mv \"$PROJECT/.claude/settings.json.tmp\" \"$PROJECT/.claude/settings.json\""
      fi
    fi

    # Print the plugin's external prerequisites as a post-install note.
    if [ "$DRY_RUN" = false ] && command -v jq >/dev/null 2>&1; then
      local reqs
      reqs=$(jq -r '.requires // [] | join(", ")' "$pdir/plugin.json")
      if [ -n "$reqs" ]; then
        echo "   note: requires: $reqs — set up before using this plugin."
      fi
    fi
  done
}

# ── Target: Claude Code ─────────────────────────────────────────────────────

install_claude() {
  echo "Installing dat-devkit ($LANG_LABEL) into $PROJECT/.claude/"

  # Clean fully-managed directories (safe to replace entirely)
  run_or_preview "rm -rf .claude/{rules,hooks,agents,bin}" \
    "rm -rf \"$PROJECT/.claude/rules\" \"$PROJECT/.claude/hooks\" \"$PROJECT/.claude/agents\" \"$PROJECT/.claude/bin\""
  run_or_preview "mkdir -p .claude/{rules,hooks,skills}" \
    "mkdir -p \"$PROJECT/.claude/rules\" \"$PROJECT/.claude/hooks\" \"$PROJECT/.claude/skills\""

  echo "-> Common rules..."
  run_or_preview "cp harness/common/rules/* -> .claude/rules/" \
    "cp \"$SCRIPT_DIR/harness/common/rules/\"* \"$PROJECT/.claude/rules/\""

  # Install language-specific rules into subdirectories so multiple languages
  # don't overwrite each other (e.g. rules/typescript/security.md vs rules/python/security.md)
  for lang in "${LANGUAGES[@]}"; do
    if [ -d "$SCRIPT_DIR/harness/$lang/rules" ]; then
      echo "-> $lang rules..."
      run_or_preview "mkdir + cp harness/$lang/rules/* -> .claude/rules/$lang/" \
        "mkdir -p \"$PROJECT/.claude/rules/$lang\" && cp \"$SCRIPT_DIR/harness/$lang/rules/\"* \"$PROJECT/.claude/rules/$lang/\""
    fi
  done

  echo "-> CLAUDE.md and settings.json..."
  run_or_preview "cp CLAUDE.md -> .claude/" \
    "cp \"$SCRIPT_DIR/harness/common/CLAUDE.md\" \"$PROJECT/.claude/CLAUDE.md\""
  run_or_preview "cp settings.json -> .claude/" \
    "cp \"$SCRIPT_DIR/harness/common/settings.json\" \"$PROJECT/.claude/settings.json\""

  echo "-> settings.local.json (statusline — engineer-local override)..."
  LOCAL_SETTINGS="$PROJECT/.claude/settings.local.json"
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] merge or copy settings.local.json"
  elif [ -f "$LOCAL_SETTINGS" ] && command -v jq >/dev/null 2>&1; then
    TEMPLATE="$SCRIPT_DIR/harness/common/settings.local.json"
    MERGED=$(jq -s '.[0] * .[1]' "$LOCAL_SETTINGS" "$TEMPLATE")
    printf '%s\n' "$MERGED" > "$LOCAL_SETTINGS"
    echo "   (merged statusLine into existing settings.local.json)"
  else
    cp "$SCRIPT_DIR/harness/common/settings.local.json" "$LOCAL_SETTINGS"
  fi

  echo "-> devkit-plan.json (statusline budgets and git workflow config)..."
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] copy devkit-plan.json (if not present)"
  elif [ ! -f "$PROJECT/.claude/devkit-plan.json" ]; then
    cp "$SCRIPT_DIR/harness/common/devkit-plan.json" "$PROJECT/.claude/devkit-plan.json"
  else
    echo "   (kept existing — edit to adjust session/weekly budgets or git_workflow ticket format)"
  fi

  echo "-> Hooks..."
  run_or_preview "cp hooks/*.sh -> .claude/hooks/" \
    "cp \"$SCRIPT_DIR/harness/common/hooks/\"*.sh \"$PROJECT/.claude/hooks/\" && chmod +x \"$PROJECT/.claude/hooks/\"*.sh"

  # Install language-specific hooks for each language
  for lang in "${LANGUAGES[@]}"; do
    if [ -d "$SCRIPT_DIR/harness/$lang/hooks" ]; then
      echo "-> $lang hooks..."
      # Copy language-specific hook scripts
      for src in "$SCRIPT_DIR/harness/$lang/hooks/"*.sh; do
        [ -f "$src" ] || continue
        run_or_preview "cp $(basename "$src") -> .claude/hooks/" \
          "cp \"$src\" \"$PROJECT/.claude/hooks/\" && chmod +x \"$PROJECT/.claude/hooks/$(basename "$src")\""
      done
      # Merge hooks-extend.json into settings.json (appends hook entries)
      EXTEND="$SCRIPT_DIR/harness/$lang/hooks/hooks-extend.json"
      if [ -f "$EXTEND" ] && command -v jq >/dev/null 2>&1; then
        run_or_preview "merge $lang hook entries into settings.json" \
          "jq -s '.[0].hooks as \$base | .[1].hooks as \$ext |
            .[0] | .hooks = (\$base | to_entries | map(
              .key as \$k | .value as \$v |
              if (\$ext | has(\$k)) then .value = \$v + \$ext[\$k] else . end
            ) | from_entries)
          ' \"$PROJECT/.claude/settings.json\" \"$EXTEND\" > \"$PROJECT/.claude/settings.json.tmp\" && mv \"$PROJECT/.claude/settings.json.tmp\" \"$PROJECT/.claude/settings.json\""
      fi
    fi
  done

  echo "-> Skills..."
  run_or_preview "cp -r skills/* -> .claude/skills/" \
    "cp -r \"$SCRIPT_DIR/harness/common/skills/\"* \"$PROJECT/.claude/skills/\""

  echo "-> Agents..."
  run_or_preview "mkdir + cp agents/* -> .claude/agents/" \
    "mkdir -p \"$PROJECT/.claude/agents\" && cp \"$SCRIPT_DIR/harness/common/agents/\"* \"$PROJECT/.claude/agents/\""

  echo "-> Bin..."
  run_or_preview "mkdir + cp bin/* -> .claude/bin/" \
    "mkdir -p \"$PROJECT/.claude/bin\" && for src in \"$SCRIPT_DIR/harness/common/bin/\"*; do [ -f \"\$src\" ] && cp \"\$src\" \"$PROJECT/.claude/bin/\"; done && chmod +x \"$PROJECT/.claude/bin/\"*"

  # Opt-in plugins (after core install so their files layer on top)
  install_plugins

  if [ "$DRY_RUN" = false ]; then
    echo ""
    echo "Done! dat-devkit installed in $PROJECT/.claude/"
    echo ""
    echo "Languages: $LANG_LABEL"
    if [ ${#PLUGINS[@]} -gt 0 ]; then
      echo "Plugins:   $(IFS=', '; echo "${PLUGINS[*]}")"
    fi
    echo ""
    echo "Rules:"
    find "$PROJECT/.claude/rules/" -name '*.md' | sort | sed "s|$PROJECT/.claude/rules/||" | sed 's/^/  /'
    echo ""
    echo "Skills:"
    ls "$PROJECT/.claude/skills/" | sed 's/^/  /'
    echo ""
    echo "Agents:"
    ls "$PROJECT/.claude/agents/" | sed 's/^/  /'
    echo ""
    echo "Bin:"
    ls "$PROJECT/.claude/bin/" | sed 's/^/  /'
    echo ""
    echo "Open Claude Code in $PROJECT — hooks fire automatically."
  else
    echo ""
    echo "[dry-run] No files written."
  fi
}

# ── Target: OpenAI Codex CLI ────────────────────────────────────────────────

install_codex() {
  local dest="$PROJECT/.codex"
  echo "Installing dat-devkit ($LANG_LABEL) into $dest/"
  echo ""
  echo "Note: Codex supports AGENTS.md for instructions and skill directories"
  echo "      (one folder per skill, each with a SKILL.md). Hooks, agents, and"
  echo "      Claude-only sub-agent dispatch are not available — skills drive"
  echo "      multi-phase work directly in-session."
  echo ""

  run_or_preview "mkdir -p .codex/" "mkdir -p \"$dest\""

  echo "-> Building AGENTS.md from harness rules..."
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] concatenate rules -> .codex/AGENTS.md"
  else
    {
      echo "# dat-devkit Engineering Guidelines"
      echo ""
      echo "You are an AI pair programmer. Follow these rules when writing,"
      echo "reviewing, or modifying code in this repository."
      echo ""
      echo "Languages in this project: $LANG_LABEL"
      echo ""
      echo "---"
      build_rules_bundle
    } > "$dest/AGENTS.md"
  fi

  echo "-> Skills (core + any --with plugins)..."
  install_codex_skills

  echo ""
  if [ "$DRY_RUN" = false ]; then
    echo "Done! dat-devkit installed in $dest/"
    echo "  AGENTS.md: $(wc -l < "$dest/AGENTS.md") lines"
    if [ -d "$dest" ]; then
      local skill_count
      skill_count=$(find "$dest" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')
      echo "  Skills:    $skill_count"
      for s in "$dest"/*/; do
        [ -d "$s" ] || continue
        echo "    - $(basename "$s")"
      done
    fi
  else
    echo "[dry-run] No files written."
  fi
}

# ── Target: Google Gemini CLI ───────────────────────────────────────────────

install_gemini() {
  local dest="$PROJECT/.gemini"
  echo "Installing dat-devkit ($LANG_LABEL) into $dest/"
  echo ""
  echo "Note: Gemini CLI supports GEMINI.md for instructions and skill"
  echo "      directories (one folder per skill, each with a SKILL.md). The"
  echo "      same skill layout Codex uses is reused here."
  echo ""

  run_or_preview "mkdir -p .gemini/" "mkdir -p \"$dest\""

  echo "-> Building GEMINI.md from harness rules..."
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] concatenate rules -> .gemini/GEMINI.md"
  else
    {
      echo "# dat-devkit Engineering Guidelines"
      echo ""
      echo "You are an AI pair programmer. Follow these rules when writing,"
      echo "reviewing, or modifying code in this repository."
      echo ""
      echo "Languages in this project: $LANG_LABEL"
      echo ""
      echo "---"
      build_rules_bundle
    } > "$dest/GEMINI.md"
  fi

  echo "-> Skills (core + any --with plugins)..."
  install_gemini_skills

  echo ""
  if [ "$DRY_RUN" = false ]; then
    echo "Done! dat-devkit installed in $dest/"
    echo "  GEMINI.md: $(wc -l < "$dest/GEMINI.md") lines"
    if [ -d "$dest" ]; then
      local skill_count
      skill_count=$(find "$dest" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')
      echo "  Skills:    $skill_count"
      for s in "$dest"/*/; do
        [ -d "$s" ] || continue
        echo "    - $(basename "$s")"
      done
    fi
  else
    echo "[dry-run] No files written."
  fi
}

# ── Target: Hermes Agent ────────────────────────────────────────────────────

install_hermes() {
  local dest="$PROJECT/.hermes"
  local agents_md="$PROJECT/AGENTS.md"
  echo "Installing dat-devkit ($LANG_LABEL) into $dest/ + $agents_md"

  # ── Layout ──────────────────────────────────────────────────────────
  # .hermes/
  #   rules/         (common + language-specific, same shape as .claude/rules/)
  #   agents/        (role briefs for delegate_task)
  #   workflows/     (orchestration playbooks; Claude's "skills" equivalent)
  #   git-hooks/     (source hooks symlinked into .git/hooks/)
  #   bin/           (helper scripts)
  #   devkit-plan.json
  # AGENTS.md        (at repo root; Hermes's primary entry — like CLAUDE.md)

  # Clean fully-managed dirs
  run_or_preview "rm -rf .hermes/{rules,agents,workflows,git-hooks,bin}" \
    "rm -rf \"$dest/rules\" \"$dest/agents\" \"$dest/workflows\" \"$dest/git-hooks\" \"$dest/bin\""
  run_or_preview "mkdir -p .hermes/{rules,agents,workflows,git-hooks,bin,.devkit}" \
    "mkdir -p \"$dest/rules\" \"$dest/agents\" \"$dest/workflows\" \"$dest/git-hooks\" \"$dest/bin\" \"$dest/.devkit\""

  echo "-> Common rules..."
  run_or_preview "cp harness/common/rules/* -> .hermes/rules/" \
    "cp \"$SCRIPT_DIR/harness/common/rules/\"* \"$dest/rules/\""

  # Language-specific rules into subdirectories (same convention as claude target)
  for lang in "${LANGUAGES[@]}"; do
    if [ -d "$SCRIPT_DIR/harness/$lang/rules" ]; then
      echo "-> $lang rules..."
      run_or_preview "mkdir + cp harness/$lang/rules/* -> .hermes/rules/$lang/" \
        "mkdir -p \"$dest/rules/$lang\" && cp \"$SCRIPT_DIR/harness/$lang/rules/\"* \"$dest/rules/$lang/\""
    fi
  done

  echo "-> Agents (role briefs)..."
  run_or_preview "cp harness/hermes/agents/* -> .hermes/agents/" \
    "cp \"$SCRIPT_DIR/harness/hermes/agents/\"*.md \"$dest/agents/\""

  echo "-> Workflows..."
  run_or_preview "cp harness/hermes/workflows/* -> .hermes/workflows/" \
    "cp \"$SCRIPT_DIR/harness/hermes/workflows/\"*.md \"$dest/workflows/\""

  echo "-> Git hook sources..."
  run_or_preview "cp harness/hermes/git-hooks/* -> .hermes/git-hooks/" \
    "cp \"$SCRIPT_DIR/harness/hermes/git-hooks/\"* \"$dest/git-hooks/\" && chmod +x \"$dest/git-hooks/\"pre-commit \"$dest/git-hooks/\"commit-msg \"$dest/git-hooks/\"pre-push"

  echo "-> Bin (helper scripts)..."
  run_or_preview "cp harness/common/bin/* -> .hermes/bin/" \
    "for src in \"$SCRIPT_DIR/harness/common/bin/\"*; do [ -f \"\$src\" ] && cp \"\$src\" \"$dest/bin/\"; done && chmod +x \"$dest/bin/\"* 2>/dev/null || true"

  echo "-> devkit-plan.json..."
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] copy devkit-plan.json (if not present)"
  elif [ ! -f "$dest/devkit-plan.json" ]; then
    cp "$SCRIPT_DIR/harness/common/devkit-plan.json" "$dest/devkit-plan.json"
  else
    echo "   (kept existing — edit to adjust git_workflow ticket format / protected branches)"
  fi

  # ── AGENTS.md at repo root ──────────────────────────────────────────
  echo "-> AGENTS.md (repo root)..."
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] copy harness/hermes/AGENTS.md -> $agents_md (back up existing to AGENTS.md.bak)"
  else
    if [ -f "$agents_md" ] && ! cmp -s "$agents_md" "$SCRIPT_DIR/harness/hermes/AGENTS.md"; then
      echo "   (existing AGENTS.md detected — backing up to AGENTS.md.bak)"
      mv "$agents_md" "$agents_md.bak"
    fi
    cp "$SCRIPT_DIR/harness/hermes/AGENTS.md" "$agents_md"
  fi

  # ── Install git hooks as symlinks into .git/hooks/ ──────────────────
  echo "-> Git hook installation..."
  local git_dir
  git_dir=$(cd "$PROJECT" && git rev-parse --git-dir 2>/dev/null || true)
  if [ -z "$git_dir" ]; then
    echo "   (not a git repository — skipping .git/hooks/ symlinks)"
    echo "   Run 'git init' in $PROJECT then re-run this installer to wire hooks."
  else
    # git rev-parse --git-dir returns either '.git' (relative) or an absolute
    # path (worktrees / submodules). Normalise to absolute.
    case "$git_dir" in
      /*) ;;
      *) git_dir="$PROJECT/$git_dir" ;;
    esac
    local hooks_dir="$git_dir/hooks"
    if [ "$DRY_RUN" = true ]; then
      echo "  [dry-run] mkdir -p $hooks_dir"
      echo "  [dry-run] symlink pre-commit, commit-msg, pre-push -> .hermes/git-hooks/<name>"
    else
      mkdir -p "$hooks_dir"
      for hook in pre-commit commit-msg pre-push; do
        local target="$hooks_dir/$hook"
        local source_abs="$dest/git-hooks/$hook"
        # If it's already a symlink pointing where we want, leave it alone.
        if [ -L "$target" ] && [ "$(readlink "$target")" = "$source_abs" ]; then
          continue
        fi
        # If a non-symlink file exists, back it up.
        if [ -e "$target" ] && [ ! -L "$target" ]; then
          mv "$target" "$target.bak"
          echo "   (existing $hook hook backed up to $hook.bak)"
        fi
        # If it's a stale symlink, remove it.
        if [ -L "$target" ]; then
          rm "$target"
        fi
        ln -s "$source_abs" "$target"
      done
    fi
  fi

  # ── .gitignore additions ────────────────────────────────────────────
  echo "-> .gitignore..."
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] append .hermes/.devkit/ and .devkit/ to .gitignore (if missing)"
  else
    local gi="$PROJECT/.gitignore"
    touch "$gi"
    for pat in ".hermes/.devkit/" ".devkit/"; do
      if ! grep -qxF "$pat" "$gi" 2>/dev/null; then
        # Add a section header if file is empty or doesn't already have devkit entries
        if ! grep -q "devkit" "$gi" 2>/dev/null; then
          { [ -s "$gi" ] && tail -c1 "$gi" | xxd 2>/dev/null | grep -q '0a' || printf '\n' >> "$gi"; } 2>/dev/null
          printf '\n# dat-devkit (Hermes)\n' >> "$gi"
        fi
        printf '%s\n' "$pat" >> "$gi"
      fi
    done
  fi

  if [ "$DRY_RUN" = false ]; then
    echo ""
    echo "Done! dat-devkit (Hermes target) installed in $PROJECT/"
    echo ""
    echo "Languages: $LANG_LABEL"
    echo ""
    echo "Rules:"
    find "$dest/rules/" -name '*.md' 2>/dev/null | sort | sed "s|$dest/rules/||" | sed 's/^/  /'
    echo ""
    echo "Agents:"
    ls "$dest/agents/" 2>/dev/null | sed 's/^/  /'
    echo ""
    echo "Workflows:"
    ls "$dest/workflows/" 2>/dev/null | sed 's/^/  /'
    echo ""
    if [ -n "${git_dir:-}" ]; then
      echo "Git hooks (installed into ${git_dir}/hooks/):"
      for hook in pre-commit commit-msg pre-push; do
        if [ -L "${git_dir}/hooks/$hook" ]; then
          echo "  $hook -> $(readlink "${git_dir}/hooks/$hook")"
        fi
      done
      echo ""
    fi
    echo "Next:"
    echo "  - Hermes will read AGENTS.md automatically when run inside $PROJECT."
    echo "  - Git hooks enforce branch-name, secrets, and protected-branch rules on every commit/push."
    echo "  - Customize git workflow in $dest/devkit-plan.json (git_workflow section)."
  else
    echo ""
    echo "[dry-run] No files written."
  fi
}

# ── Dispatch ─────────────────────────────────────────────────────────────────

case "$TARGET" in
  claude) install_claude ;;
  codex)  install_codex ;;
  gemini) install_gemini ;;
  hermes) install_hermes ;;
esac
