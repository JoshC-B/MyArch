PKGLIST="pkglist-pacman.txt"

if [ ! -f "$PKGLIST" ]; then
    err "$PKGLIST not found"
    exit 1
fi

log "installing $(wc -l < "$PKGLIST") official packages (pacman -S --needed skips anything already installed)"
run sudo pacman -S --needed --noconfirm - < "$PKGLIST"
