#!/usr/bin/env bash
# Shared helper functions. Sourced by install.sh and every module.
# All functions are safe to call repeatedly (idempotent).

set -euo pipefail

# --- logging -----------------------------------------------------------
COLOR_GREEN='\033[0;32m'
COLOR_YELLOW='\033[0;33m'
COLOR_RED='\033[0;31m'
COLOR_RESET='\033[0m'

log()   { echo -e "${COLOR_GREEN}[+]${COLOR_RESET} $*"; }
warn()  { echo -e "${COLOR_YELLOW}[!]${COLOR_RESET} $*" >&2; }
err()   { echo -e "${COLOR_RED}[x]${COLOR_RESET} $*" >&2; }
skip()  { echo -e "    ${COLOR_YELLOW}skip:${COLOR_RESET} $*"; }

# --- dry-run support -----------------------------------------------------
# DRY_RUN is exported by install.sh if --dry-run was passed.
run() {
    if [ "${DRY_RUN:-0}" = "1" ]; then
        echo "    (dry-run) would run: $*"
    else
        "$@"
    fi
}

# --- package checks ------------------------------------------------------
is_installed() {
    pacman -Qi "$1" &>/dev/null
}

# --- file/line helpers ----------------------------------------------------
ensure_line_in_file() {
    # ensure_line_in_file <line> <file>
    local line="$1" file="$2"
    if [ ! -f "$file" ]; then
        warn "$file does not exist, cannot add line: $line"
        return 1
    fi
    if grep -qF "$line" "$file"; then
        skip "already present in $file: $line"
    else
        log "adding to $file: $line"
        run bash -c "echo '$line' | sudo tee -a '$file' >/dev/null"
    fi
}

ensure_symlink() {
    # ensure_symlink <source> <target>
    local source="$1" target="$2"
    if [ -L "$target" ] && [ "$(readlink -f "$target")" = "$(readlink -f "$source")" ]; then
        skip "symlink already correct: $target"
        return 0
    fi
    mkdir -p "$(dirname "$target")"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        warn "$target exists and is not a symlink — backing up to $target.bak"
        mv "$target" "$target.bak"
    fi
    log "linking $target -> $source"
    ln -sf "$source" "$target"
}

# Replace (or insert) a marked block in a config file, rather than
# blindly appending every run.
#   ensure_managed_block <file> <marker_name> <content>
ensure_managed_block() {
    local file="$1" marker="$2" content="$3"
    local begin="# BEGIN MYARCH-${marker}"
    local end="# END MYARCH-${marker}"

    if [ ! -f "$file" ]; then
        warn "$file does not exist"
        return 1
    fi

    if grep -qF "$begin" "$file"; then
        # Replace existing block
        local tmp
        tmp="$(mktemp)"
        awk -v b="$begin" -v e="$end" '
            $0==b {print; skip=1; next}
            $0==e {print; skip=0; next}
            !skip {print}
        ' "$file" > "$tmp"
        # Re-insert fresh content between markers
        awk -v b="$begin" -v e="$end" -v c="$content" '
            {print}
            $0==b {print c}
        ' "$tmp" | sudo tee "$file" >/dev/null
        rm -f "$tmp"
        skip "managed block '$marker' already existed in $file, refreshed content"
    else
        log "adding managed block '$marker' to $file"
        run bash -c "printf '\n%s\n%s\n%s\n' '$begin' '$content' '$end' | sudo tee -a '$file' >/dev/null"
    fi
}

require_cmd() {
    command -v "$1" &>/dev/null
}
