#!/usr/bin/env bash
# Animbreaker installer — installs the skill into AI coding agents.
set -euo pipefail

VERSION="1.0.1"
SKILL_NAME="animbreaker"
DEFAULT_REPO="https://github.com/akufikri/AnimeBreaker.git"
DEFAULT_RAW="https://raw.githubusercontent.com/akufikri/AnimeBreaker"
DEFAULT_REF="main"

REPO_URL="${ANIMBREAKER_REPO:-$DEFAULT_REPO}"
REF="$DEFAULT_REF"
TARGET_SPEC=""
PROJECT=0
DRY_RUN=0
UNINSTALL=0
BACKUP=0
CUSTOM_DIR=""
SOURCE_DIR=""
ZIP_PATH=""
OPEN_URL=0

TARGETS=()
TMP_SOURCE=""
TMP_STAGE=""

cleanup() {
  if [[ -n "$TMP_SOURCE" && -d "$TMP_SOURCE" ]]; then rm -rf "$TMP_SOURCE"; fi
  if [[ -n "$TMP_STAGE" && -d "$TMP_STAGE" ]]; then rm -rf "$TMP_STAGE"; fi
}
trap cleanup EXIT

say() { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<EOF
Animbreaker installer v${VERSION}

Usage:
  breaker.sh [options]
  curl -fsSL ${DEFAULT_RAW}/${DEFAULT_REF}/breaker.sh | bash

Installs the animbreaker skill into supported AI agents. With no target,
installs into every local agent and builds the Claude AI upload package.

Targets (comma-separated):
  all          codex, claude, omp, opencode, agents, claude-ai (default)
  codex        Codex CLI            ~/.codex/skills/${SKILL_NAME}
  claude       Claude Code         ~/.claude/skills/${SKILL_NAME}
  omp          oh-my-pi / omp      ~/.omp/agent/skills/${SKILL_NAME}
  opencode     OpenCode            ~/.config/opencode/skills/${SKILL_NAME}
  agents       Agent Skills root   ~/.agents/skills/${SKILL_NAME}
  claude-ai    Claude AI / Studio  builds ${SKILL_NAME}-claude-skill.zip
               Aliases: claude-studio, claude-ai-studio

Options:
  -t, --target LIST     Comma-separated targets (default: all)
      --project         Install into current project instead of home
      --dir PATH        Install into a custom skills root: PATH/${SKILL_NAME}
      --source PATH     Use a local skill directory as source
      --repo URL        Git repository to clone for remote installs
      --ref REF         Git branch or tag to install (default: main)
      --zip PATH        Output path for the Claude skill zip
      --open            Open the Claude skills upload page after install
      --uninstall       Remove the skill from selected targets
      --backup          Back up an existing install before replacing it
      --dry-run         Print actions without changing files
  -h, --help            Show this help
  -V, --version         Show installer version

Examples:
  breaker.sh
  breaker.sh --target codex,claude,omp
  breaker.sh --target claude-ai --zip ~/Desktop/animbreaker.zip
  breaker.sh --project
  breaker.sh --dir ~/.config/my-agent/skills
  breaker.sh --uninstall --target all
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--target) [[ $# -ge 2 ]] || die "--target needs a value"; TARGET_SPEC="$2"; shift 2 ;;
    --target=*) TARGET_SPEC="${1#*=}"; shift ;;
    --project) PROJECT=1; shift ;;
    --dir) [[ $# -ge 2 ]] || die "--dir needs a value"; CUSTOM_DIR="$2"; shift 2 ;;
    --dir=*) CUSTOM_DIR="${1#*=}"; shift ;;
    --source) [[ $# -ge 2 ]] || die "--source needs a value"; SOURCE_DIR="$2"; shift 2 ;;
    --source=*) SOURCE_DIR="${1#*=}"; shift ;;
    --repo) [[ $# -ge 2 ]] || die "--repo needs a value"; REPO_URL="$2"; shift 2 ;;
    --repo=*) REPO_URL="${1#*=}"; shift ;;
    --ref) [[ $# -ge 2 ]] || die "--ref needs a value"; REF="$2"; shift 2 ;;
    --ref=*) REF="${1#*=}"; shift ;;
    --zip) [[ $# -ge 2 ]] || die "--zip needs a value"; ZIP_PATH="$2"; shift 2 ;;
    --zip=*) ZIP_PATH="${1#*=}"; shift ;;
    --open) OPEN_URL=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    --backup) BACKUP=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    -V|--version) echo "breaker.sh $VERSION"; exit 0 ;;
    *) die "unknown option: $1 (try --help)" ;;
  esac
done

normalize_target() {
  case "$1" in
    codex|codex-cli) echo "codex" ;;
    claude|claude-code) echo "claude" ;;
    omp|oh-my-pi|pi) echo "omp" ;;
    opencode|open-code) echo "opencode" ;;
    agents|agent|universal|agent-skills) echo "agents" ;;
    claude-ai|claude-studio|claude-ai-studio|claudeai) echo "claude-ai" ;;
    custom|dir) echo "custom" ;;
    all|ALL) echo "all" ;;
    *) echo "invalid:$1" ;;
  esac
}

add_target() {
  local t="$1" existing
  for existing in "${TARGETS[@]:-}"; do
    [[ "$existing" == "$t" ]] && return 0
  done
  TARGETS+=("$t")
}

if [[ -n "$TARGET_SPEC" ]]; then
  IFS=',' read -r -a requested <<< "$TARGET_SPEC"
  for raw in "${requested[@]}"; do
    raw="$(printf '%s' "$raw" | tr -d '[:space:]')"
    [[ -n "$raw" ]] || continue
    t="$(normalize_target "$raw")"
    case "$t" in
      invalid:*) die "unknown target: ${t#invalid:} (try --help)" ;;
      all)
        for base in codex claude omp opencode agents claude-ai; do add_target "$base"; done
        ;;
      *) add_target "$t" ;;
    esac
  done
else
  if [[ -n "$CUSTOM_DIR" ]]; then
    add_target "custom"
  else
    for base in codex claude omp opencode agents claude-ai; do add_target "$base"; done
  fi
fi

if [[ -n "$CUSTOM_DIR" ]]; then
  add_target "custom"
fi
if [[ " ${TARGETS[*]} " == *" custom "* && -z "$CUSTOM_DIR" ]]; then
  die "--target custom needs --dir PATH"
fi

resolve_source() {
  if [[ -n "$SOURCE_DIR" ]]; then
    [[ -d "$SOURCE_DIR" ]] || die "source directory not found: $SOURCE_DIR"
    SOURCE_DIR="$(cd "$SOURCE_DIR" && pwd)"
    [[ -f "$SOURCE_DIR/SKILL.md" ]] || die "no SKILL.md in source: $SOURCE_DIR"
    SRC="$SOURCE_DIR"
    return 0
  fi

  local script_dir=""
  if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]:-}" ]]; then
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd || true)"
  fi
  if [[ -n "$script_dir" && -f "$script_dir/SKILL.md" && -f "$script_dir/breaker.sh" ]]; then
    SRC="$script_dir"
    return 0
  fi

  TMP_SOURCE="$(mktemp -d "${TMPDIR:-/tmp}/animbreaker-src.XXXXXX")"
  if command -v git >/dev/null 2>&1; then
    say "Fetching ${REPO_URL} (${REF})..."
    if git clone --depth 1 --branch "$REF" "$REPO_URL" "$TMP_SOURCE/repo" >/dev/null 2>&1; then
      SRC="$TMP_SOURCE/repo"
    else
      warn "git clone failed; trying tarball"
    fi
  fi
  if [[ -z "${SRC:-}" ]]; then
    command -v curl >/dev/null 2>&1 || die "need git or curl for remote install"
    local base repo_path tarball
    base="$REPO_URL"
    base="${base%.git}"
    base="${base#https://github.com/}"
    repo_path="$base"
    tarball="https://github.com/${repo_path}/archive/${REF}.tar.gz"
    say "Downloading ${tarball}..."
    curl -fsSL "$tarball" | tar -xz -C "$TMP_SOURCE" || die "download failed: $tarball"
    local found
    found="$(find "$TMP_SOURCE" -maxdepth 2 -name SKILL.md -print -quit 2>/dev/null || true)"
    [[ -n "$found" ]] || die "downloaded archive has no SKILL.md"
    SRC="$(dirname "$found")"
  fi
  [[ -f "$SRC/SKILL.md" ]] || die "no SKILL.md found in fetched source"
}

copy_skill() {
  local src="$1" dest="$2" target="$3"
  mkdir -p "$(dirname "$dest")"
  TMP_STAGE="$(dirname "$dest")/.${SKILL_NAME}.stage.$$"
  rm -rf "$TMP_STAGE"
  mkdir -p "$TMP_STAGE"
  cp -R "$src/." "$TMP_STAGE/"
  rm -rf "$TMP_STAGE/.git" "$TMP_STAGE/.DS_Store" "$TMP_STAGE/.gitignore" "$TMP_STAGE/node_modules"
  find "$TMP_STAGE" -name '.DS_Store' -delete 2>/dev/null || true
  if [[ -e "$dest" && "$BACKUP" -eq 1 ]]; then
    local backup_dir="${HOME}/.cache/animbreaker/backups"
    mkdir -p "$backup_dir"
    local stamp
    stamp="$(date +%Y%m%d-%H%M%S)"
    mv "$dest" "$backup_dir/${SKILL_NAME}-${target}-${stamp}"
    say "  backed up previous install -> $backup_dir/${SKILL_NAME}-${target}-${stamp}"
  fi
  rm -rf "$dest"
  mv "$TMP_STAGE" "$dest"
  TMP_STAGE=""
}

target_root() {
  local target="$1"
  case "$target" in
    codex) echo "${HOME}/.codex/skills" ;;
    claude) echo "${HOME}/.claude/skills" ;;
    omp) echo "${HOME}/.omp/agent/skills" ;;
    opencode) echo "${HOME}/.config/opencode/skills" ;;
    agents) echo "${HOME}/.agents/skills" ;;
    custom) echo "$CUSTOM_DIR" ;;
  esac
}

project_root() {
  local target="$1"
  case "$target" in
    codex|agents) echo "${PWD}/.agents/skills" ;;
    claude) echo "${PWD}/.claude/skills" ;;
    omp) echo "${PWD}/.omp/skills" ;;
    opencode) echo "${PWD}/.opencode/skills" ;;
    custom) echo "$CUSTOM_DIR" ;;
  esac
}

target_label() {
  case "$1" in
    codex) echo "Codex CLI" ;;
    claude) echo "Claude Code" ;;
    omp) echo "omp" ;;
    opencode) echo "OpenCode" ;;
    agents) echo "Agent Skills" ;;
    custom) echo "Custom" ;;
    claude-ai) echo "Claude AI / Studio" ;;
  esac
}

build_claude_zip() {
  local out="${ZIP_PATH:-${PWD}/${SKILL_NAME}-claude-skill.zip}"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    say "  [dry-run] Claude skill package -> $out"
    return 0
  fi
  local tmp
  tmp="$(mktemp -d "${TMPDIR:-/tmp}/animbreaker-zip.XXXXXX")"
  mkdir -p "$tmp/$SKILL_NAME"
  cp -R "$SRC/." "$tmp/$SKILL_NAME/"
  rm -rf "$tmp/$SKILL_NAME/.git" "$tmp/$SKILL_NAME/.DS_Store" "$tmp/$SKILL_NAME/.gitignore" "$tmp/$SKILL_NAME/node_modules"
  find "$tmp/$SKILL_NAME" -name '.DS_Store' -delete 2>/dev/null || true
  mkdir -p "$(dirname "$out")"
  rm -f "$out"
  if command -v zip >/dev/null 2>&1; then
    ( cd "$tmp" && zip -qr "$out" "$SKILL_NAME" )
  elif command -v python3 >/dev/null 2>&1; then
    python3 - "$tmp" "$out" "$SKILL_NAME" <<'PY'
import os, sys, zipfile
root, out, name = sys.argv[1], sys.argv[2], sys.argv[3]
base = os.path.join(root, name)
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for dirpath, dirnames, filenames in os.walk(base):
        dirnames[:] = [d for d in dirnames if d not in (".git", "__pycache__")]
        for fn in filenames:
            if fn == ".DS_Store":
                continue
            full = os.path.join(dirpath, fn)
            z.write(full, os.path.relpath(full, root))
PY
  else
    rm -rf "$tmp"
    die "need zip or python3 to build the Claude skill package"
  fi
  rm -rf "$tmp"
  say "  ✓ Claude skill package -> $out"
}

open_claude_page() {
  local url="https://claude.ai/customize/skills/yours"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    say "  [dry-run] open $url"
    return 0
  fi
  if command -v open >/dev/null 2>&1 && [[ "$(uname -s)" == "Darwin" ]]; then
    open "$url" >/dev/null 2>&1 || true
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$url" >/dev/null 2>&1 || true
  fi
}

resolve_source

say "Animbreaker installer v${VERSION}"
say "Source: $SRC"
say ""

claude_zip_used=""

if [[ "$UNINSTALL" -eq 1 ]]; then
  for t in "${TARGETS[@]}"; do
    if [[ "$t" == "claude-ai" ]]; then
      say "Claude AI / Studio: remove the skill in the Claude UI: https://claude.ai/customize/skills/yours"
      continue
    fi
    root="$(target_root "$t")"
    [[ "$PROJECT" -eq 1 ]] && root="$(project_root "$t")"
    dest="${root}/${SKILL_NAME}"
    if [[ "$DRY_RUN" -eq 1 ]]; then
      say "  [dry-run] remove ${dest}"
    elif [[ -e "$dest" ]]; then
      rm -rf "$dest"
      say "  ✓ removed $(target_label "$t") -> ${dest}"
    else
      say "  - not installed: $(target_label "$t") -> ${dest}"
    fi
  done
  exit 0
fi

for t in "${TARGETS[@]}"; do
  if [[ "$t" == "claude-ai" ]]; then
    build_claude_zip
    claude_zip_used="${ZIP_PATH:-${PWD}/${SKILL_NAME}-claude-skill.zip}"
    continue
  fi
  root="$(target_root "$t")"
  [[ "$PROJECT" -eq 1 ]] && root="$(project_root "$t")"
  dest="${root}/${SKILL_NAME}"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    say "  [dry-run] $(target_label "$t") -> ${dest}"
  else
    copy_skill "$SRC" "$dest" "$t"
    say "  ✓ $(target_label "$t") -> ${dest}"
  fi
done

say ""
say "Done. Invoke the skill in your agent with:"
say "  Use \$animbreaker to create a 12-second original anime scene."

if [[ -n "$claude_zip_used" ]]; then
  say ""
  say "Claude AI / Claude AI Studio:"
  say "  1. Open https://claude.ai/customize/skills/yours"
  say "  2. Add -> Upload skill"
  say "  3. Upload: ${claude_zip_used}"
  if [[ "$OPEN_URL" -eq 1 ]]; then open_claude_page; fi
fi

say ""
say "Re-run breaker.sh with --dry-run to preview changes."
