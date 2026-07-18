#!/usr/bin/env bash
# Idempotent post-install setup for a stock Arch install.
# Safe to re-run any time — every module checks state before changing it.
#
# Usage:
#   ./install.sh              run everything
#   ./install.sh --dry-run    show what would happen, change nothing
#   ./install.sh 10 20        run only modules matching these prefixes

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

export DRY_RUN=0
FILTERS=()

for arg in "$@"; do
    case "$arg" in
        --dry-run) export DRY_RUN=1 ;;
        *) FILTERS+=("$arg") ;;
    esac
done

source lib/helpers.sh

if [ "$DRY_RUN" = "1" ]; then
    warn "DRY RUN — no changes will be made"
fi

for module in modules/*.sh; do
    name="$(basename "$module")"

    if [ "${#FILTERS[@]}" -gt 0 ]; then
        matched=0
        for f in "${FILTERS[@]}"; do
            [[ "$name" == "$f"* ]] && matched=1
        done
        [ "$matched" = "0" ] && continue
    fi

    echo ""
    log "=== running $name ==="
    source "$module"
done

echo ""
log "done."
