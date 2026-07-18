FLATPAK_LIST="flatpak-list.txt"

if is_installed flatpak; then
    skip "flatpak already installed"
else
    log "installing flatpak"
    run sudo pacman -S --needed --noconfirm flatpak
fi

if flatpak remotes | grep -q flathub; then
    skip "flathub remote already added"
else
    log "adding flathub remote"
    run flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
fi

if [ ! -f "$FLATPAK_LIST" ]; then
    err "$FLATPAK_LIST not found"
    exit 1
fi

while read -r app; do
    [ -z "$app" ] && continue
    if flatpak list --app --columns=application | grep -qx "$app"; then
        skip "flatpak already installed: $app"
    else
        log "installing flatpak: $app"
        run flatpak install -y --noninteractive flathub "$app"
    fi
done < "$FLATPAK_LIST"
