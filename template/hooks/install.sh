#!/usr/bin/env bash
# install.sh — installer for portable git hooks in target projects.
#
# Usage:
#   ./hooks/install.sh             Install/merge git hooks into .git/hooks/
#   ./hooks/install.sh --check     Report whether the hooks are active (exit 1 if not)
#   ./hooks/install.sh --uninstall Uninstall git hooks added by ai-harness
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
MODE=install

for arg in "$@"; do
  case "$arg" in
    --uninstall)
      MODE=uninstall
      ;;
    --check)
      MODE=check
      ;;
    -h|--help)
      echo "Usage: $0 [--check | --uninstall]"
      echo "Installs, checks or uninstalls ai-harness git hooks into target project."
      exit 0
      ;;
    *)
      echo "Unknown argument: $arg" >&2
      exit 1
      ;;
  esac
done

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "Error: Not inside a git repository." >&2
  exit 1
fi

REPO_ROOT="$(cd "$(git rev-parse --show-toplevel)" && pwd -P)"
case "$SCRIPT_DIR" in
  "$REPO_ROOT"/*) HOOKS_REL="${SCRIPT_DIR#"$REPO_ROOT"/}" ;;
  *) echo "Error: $SCRIPT_DIR is not inside this repository ($REPO_ROOT)." >&2; exit 1 ;;
esac

# Honours core.hooksPath and works from linked worktrees.
cd "$REPO_ROOT"
HOOKS_TARGET="$(git rev-parse --git-path hooks)"

START_MARKER="# --- AI-HARNESS-GIT-HOOKS-START ---"
END_MARKER="# --- AI-HARNESS-GIT-HOOKS-END ---"

HOOK_NAMES=("pre-commit" "commit-msg" "post-checkout")

# The block written into .git/hooks/<name>. It finds the scripts from the repo
# root at run time, so moving the project does not switch the checks off, and
# says so if they are gone (e.g. on a branch without hooks/).
dispatcher_for() {
  cat <<EOF
$START_MARKER
# Managed by ai-harness hooks/install.sh
harness_hooks_dir="\$(git rev-parse --show-toplevel)/$HOOKS_REL/$1"
if [ -d "\$harness_hooks_dir" ]; then
  for hook_script in "\$harness_hooks_dir"/*.sh; do
    if [ -x "\$hook_script" ]; then
      "\$hook_script" "\$@" || exit \$?
    else
      echo "WARNING [ai-harness]: \$hook_script is not executable; check skipped." >&2
    fi
  done
else
  echo "WARNING [ai-harness]: \$harness_hooks_dir not found; $1 checks skipped." >&2
fi
$END_MARKER
EOF
}

check_hook() {
  local hook_name="$1" target_file="$HOOKS_TARGET/$1" script
  if [[ ! -f "$target_file" ]] || ! grep -qF "$START_MARKER" "$target_file"; then
    echo "NOT INSTALLED: $hook_name"
    return 1
  elif [[ ! -x "$target_file" ]]; then
    echo "NOT EXECUTABLE: $target_file"
    return 1
  elif [[ "$(awk -v s="$START_MARKER" -v e="$END_MARKER" \
      'index($0, s) { p = 1 } p { print } index($0, e) { p = 0 }' "$target_file")" \
      != "$(dispatcher_for "$hook_name")" ]]; then
    echo "OUTDATED: $hook_name"
    return 1
  fi
  for script in "$SCRIPT_DIR/$hook_name"/*.sh; do
    if [[ ! -x "$script" ]]; then
      echo "NOT EXECUTABLE: $script"
      return 1
    fi
  done
  echo "OK: $hook_name"
}

install_hook() {
  local hook_name="$1"
  local target_file="$HOOKS_TARGET/$hook_name"
  local dispatcher
  dispatcher="$(dispatcher_for "$hook_name")"

  mkdir -p "$HOOKS_TARGET"

  if [[ ! -f "$target_file" ]]; then
    printf "#!/usr/bin/env bash\n%s\n" "$dispatcher" > "$target_file"
    chmod +x "$target_file"
    echo "Installed $hook_name hook into $target_file"
  else
    if grep -qF "$START_MARKER" "$target_file"; then
      local tmp_file block_file
      tmp_file="$(mktemp)"
      block_file="$(mktemp)"
      printf "%s\n" "$dispatcher" > "$block_file"
      awk -v start="$START_MARKER" -v end="$END_MARKER" -v block="$block_file" '
        index($0, start) > 0 { while ((getline line < block) > 0) print line; in_block = 1; next }
        index($0, end) > 0 { in_block = 0; next }
        !in_block { print }
      ' "$target_file" > "$tmp_file"
      rm -f "$block_file"
      mv "$tmp_file" "$target_file"
      chmod +x "$target_file"
      echo "Updated $hook_name hook in $target_file"
    else
      printf "\n%s\n" "$dispatcher" >> "$target_file"
      chmod +x "$target_file"
      echo "Appended $hook_name dispatcher to $target_file"
    fi
  fi
}

uninstall_hook() {
  local hook_name="$1"
  local target_file="$HOOKS_TARGET/$hook_name"

  if [[ -f "$target_file" ]] && grep -qF "$START_MARKER" "$target_file"; then
    local tmp_file
    tmp_file="$(mktemp)"
    awk -v start="$START_MARKER" -v end="$END_MARKER" '
      BEGIN { in_block = 0 }
      index($0, start) > 0 { in_block = 1; next }
      index($0, end) > 0 { in_block = 0; next }
      !in_block { print }
    ' "$target_file" > "$tmp_file"

    local remaining
    remaining=$(grep -v '^[[:space:]]*$' "$tmp_file" | grep -v '^#!/usr/bin/env bash$' | grep -v '^#!/bin/sh$' || true)
    if [[ -z "$remaining" ]]; then
      rm -f "$target_file" "$tmp_file"
      echo "Removed $hook_name hook file: $target_file"
    else
      mv "$tmp_file" "$target_file"
      chmod +x "$target_file"
      echo "Removed ai-harness dispatcher from $target_file"
    fi
  fi
}

if [[ "$MODE" == check ]]; then
  status=0
  for hook in "${HOOK_NAMES[@]}"; do
    check_hook "$hook" || status=1
  done
  [[ "$status" -eq 0 ]] || echo "Run hooks/install.sh to fix this." >&2
  exit "$status"
elif [[ "$MODE" == uninstall ]]; then
  echo "Uninstalling ai-harness git hooks from $HOOKS_TARGET..."
  for hook in "${HOOK_NAMES[@]}"; do
    uninstall_hook "$hook"
  done
  echo "Uninstall complete."
else
  echo "Installing ai-harness git hooks into $HOOKS_TARGET..."
  for hook in "${HOOK_NAMES[@]}"; do
    install_hook "$hook"
  done
  echo "Git hooks installation complete."
fi
