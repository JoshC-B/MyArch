# --- polkit rule: let 'wheel' run corectrl's helper without a password ---
POLKIT_RULE="/etc/polkit-1/rules.d/90-corectrl.rules"
POLKIT_CONTENT='polkit.addRule(function(action, subject) {
    if ((action.id == "org.corectrl.helper.init" ||
         action.id == "org.corectrl.helperkiller.init") &&
        subject.local == true &&
        subject.active == true &&
        subject.isInGroup("wheel")) {
            return polkit.Result.YES;
    }
});'

if [ -f "$POLKIT_RULE" ] && diff -q <(echo "$POLKIT_CONTENT") "$POLKIT_RULE" &>/dev/null; then
    skip "corectrl polkit rule already in place"
else
    log "writing $POLKIT_RULE"
    if [ "$DRY_RUN" = "1" ]; then
        echo "    (dry-run) would write $POLKIT_RULE"
    else
        echo "$POLKIT_CONTENT" | sudo tee "$POLKIT_RULE" >/dev/null
    fi
fi

# --- kernel flag: exposes overclock controls on AMD GPUs, persists across reboots ---
CMDLINE_FILE="/etc/kernel/cmdline"
FLAG="amdgpu.ppfeaturemask=0xffffffff"

if [ ! -f "$CMDLINE_FILE" ]; then
    warn "$CMDLINE_FILE doesn't exist — confirm your systemd-boot/mkinitcpio setup before continuing"
elif grep -q "$FLAG" "$CMDLINE_FILE"; then
    skip "$FLAG already present in $CMDLINE_FILE"
else
    log "adding $FLAG to $CMDLINE_FILE"
    if [ "$DRY_RUN" = "1" ]; then
        echo "    (dry-run) would append $FLAG to $CMDLINE_FILE"
    else
        sudo sed -i "s/\$/ $FLAG/" "$CMDLINE_FILE"
        log "regenerating boot entries"
        sudo kernel-install add "$(uname -r)" /boot/vmlinuz-linux 2>/dev/null || \
            warn "run 'sudo kernel-install' or reboot to regenerate boot entries"
    fi
fi
