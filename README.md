# myarch

Idempotent post-install setup, built from your actual EndeavourOS config.
Safe to re-run any time — every module checks state before changing anything.

## Fresh Arch install

1. Partition/install with `archinstall` — pick **systemd-boot** + **mkinitcpio**
   (mkinitcpio is the Arch default and what this script assumes; EndeavourOS
   used dracut, which we're intentionally dropping).
2. Reboot into the new system, clone this repo, then:

```bash
./install.sh
```

Use `--dry-run` first to see what would happen without changing anything:

```bash
./install.sh --dry-run
```

Run only specific modules by prefix:

```bash
./install.sh 40    # just the corectrl module
```

## Config to redo by hand after install

No dotfiles machinery here — most of what you'd be tempted to script
(Plasma panel layout, KWin shortcuts, Konsole profile, corectrl settings)
is stuff you configured by clicking through a GUI once, so reclicking it
post-install is quicker than maintaining a repo for it. Worth jotting down
before you wipe the current machine:

- Panel/taskbar layout and any custom keyboard shortcuts
- Konsole profile tweaks (colors, font)
- corectrl overclock profile values
- Display arrangement if you have multiple monitors

If `.bashrc` or `.gitconfig` have edits you care about, just copy those two
files over manually — no tooling needed for two files.

If you later find yourself hand-editing config files a lot (shell configs,
`mpv.conf`, etc. — as opposed to clicking through GUIs), that's the point
where a proper dotfiles setup (`stow` + a git repo) starts paying for
itself. Easy to bolt on later without touching anything else here.

## What's in here vs. what got dropped from your EndeavourOS list

**Dropped entirely** — EndeavourOS-specific, doesn't exist on stock Arch:
`endeavouros-*`, `eos-*`, `welcome`

**Dropped** — installer defaults you weren't actually using:
`dmraid`, `b43-fwcutter`, `f2fs-tools`, `jfsutils`, `nilfs-utils`,
`xl2tpd`, `hwdetect`, `dracut`, `kernel-install-for-dracut`, `hyprland`,
`lutris`

**Swapped**: `dracut` → `mkinitcpio` (Arch default, better wiki coverage),
`yay` → `paru` (both fine, paru is what the AUR module bootstraps)

**Kept**: everything else — your actual apps, KDE Plasma, fonts, drivers,
filesystem tools you're likely to actually need (btrfs, ntfs-3g, exfat).

## Modules

| File | Does |
|---|---|
| `00-pacman.sh` | Enables multilib, syncs package DBs |
| `10-packages.sh` | Installs `pkglist-pacman.txt` |
| `20-aur.sh` | Bootstraps paru, installs `pkglist-aur.txt` |
| `25-flatpak.sh` | Installs flatpak, adds flathub, installs `flatpak-list.txt` |
| `40-corectrl.sh` | CoreCtrl polkit rule + `amdgpu.ppfeaturemask` kernel flag |
| `50-services.sh` | Enables NetworkManager, bluetooth, sddm, firewalld |

## Still to sort out

- **165Hz display**: try setting it in System Settings → Display first.
  Only script an `xrandr --newmode` fallback if that doesn't stick after reboot.
