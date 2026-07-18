AURLIST="pkglist-aur.txt"

if require_cmd paru; then
    skip "paru already installed"
else
    log "building paru from AUR"
    if [ "$DRY_RUN" = "1" ]; then
        echo "    (dry-run) would clone and makepkg -si paru"
    else
        tmpdir="$(mktemp -d)"
        git clone --quiet https://aur.archlinux.org/paru.git "$tmpdir/paru"
        (cd "$tmpdir/paru" && makepkg -si --noconfirm)
        rm -rf "$tmpdir"
    fi
fi

if [ ! -f "$AURLIST" ]; then
    err "$AURLIST not found"
    exit 1
fi

log "installing $(wc -l < "$AURLIST") AUR packages"
run paru -S --needed --noconfirm - < "$AURLIST"
