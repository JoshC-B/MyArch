SERVICES=(
    NetworkManager
    bluetooth
    sddm
    firewalld
)

for svc in "${SERVICES[@]}"; do
    if systemctl is-enabled --quiet "$svc" 2>/dev/null; then
        skip "$svc already enabled"
    else
        log "enabling $svc"
        run sudo systemctl enable --now "$svc"
    fi
done
