# Enable multilib (needed for Steam, Wine, 32-bit GL libs, etc.)
PACMAN_CONF="/etc/pacman.conf"

if grep -qE "^\[multilib\]" "$PACMAN_CONF"; then
    skip "multilib already enabled"
else
    log "enabling multilib repo in $PACMAN_CONF"
    if [ "$DRY_RUN" = "1" ]; then
        echo "    (dry-run) would uncomment [multilib] block in $PACMAN_CONF"
    else
        sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' "$PACMAN_CONF"
    fi
fi

log "syncing package databases"
run sudo pacman -Sy --noconfirm
