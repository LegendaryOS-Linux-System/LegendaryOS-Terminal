#!/usr/bin/env bash
# LegendaryOS Terminal (WezTerm) - instalator konfiguracji.
#   ./install.sh                 -> ~/.config/wezterm (+ Flatpak, jesli jest) i ustawienie terminala KDE
#   sudo ./install.sh --system   -> /etc/wezterm, /usr/share, /etc/profile.d  (do obrazu)
#   DESTDIR=/path ./install.sh --system
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYSTEM=0; [[ "${1:-}" == "--system" ]] && SYSTEM=1
R="${DESTDIR:-}"

if (( SYSTEM )); then
  install -d "$R/etc/wezterm" "$R/usr/share/applications" "$R/usr/share/legendaryos" "$R/etc/profile.d" "$R/etc/xdg"
  cp -r "$HERE/wezterm/." "$R/etc/wezterm/"
  cp "$HERE/share/applications/legendaryos-terminal.desktop" "$R/usr/share/applications/"
  cp "$HERE/share/legendaryos/logo.ansi" "$R/usr/share/legendaryos/"
  cp "$HERE/etc/profile.d/legendaryos-terminal.sh" "$R/etc/profile.d/"
  cp "$HERE/etc/xdg/xdg-terminals.list" "$R/etc/xdg/"
  # domyslny terminal dla nowych kont KDE
  install -d "$R/etc/xdg/kdedefaults"
  if ! grep -qs '^TerminalApplication=' "$R/etc/xdg/kdedefaults/kdeglobals" 2>/dev/null; then
    printf '\n[General]\nTerminalApplication=wezterm\nTerminalService=org.wezfurlong.wezterm.desktop\n' >> "$R/etc/xdg/kdedefaults/kdeglobals"
  fi
  echo "==> zainstalowano systemowo (uzytkownik moze nadpisac w ~/.config/wezterm)"
  exit 0
fi

CFG="${XDG_CONFIG_HOME:-$HOME/.config}/wezterm"
SHARE="${XDG_DATA_HOME:-$HOME/.local/share}"
[[ -e "$CFG" && ! -e "$CFG.bak" ]] && mv "$CFG" "$CFG.bak" && echo "==> stara konfiguracja -> $CFG.bak"
mkdir -p "$CFG" "$SHARE/applications" "$SHARE/legendaryos"
cp -r "$HERE/wezterm/." "$CFG/"
# wersja Flatpak czyta konfiguracje z wlasnego katalogu
FP="$HOME/.var/app/org.wezfurlong.wezterm/config/wezterm"
[[ -d "$HOME/.var/app/org.wezfurlong.wezterm" ]] && mkdir -p "$FP" && cp -r "$HERE/wezterm/." "$FP/" && echo "==> skopiowano tez do Flatpaka"
cp "$HERE/share/applications/legendaryos-terminal.desktop" "$SHARE/applications/"
cp "$HERE/share/legendaryos/logo.ansi" "$SHARE/legendaryos/"
mkdir -p "$HOME/.config/profile.d" 2>/dev/null || true
if ! grep -qs legendaryos-terminal "$HOME/.bashrc" 2>/dev/null; then
  printf '\n# LegendaryOS Terminal\n[ -r "%s" ] && . "%s"\n' "$HERE/etc/profile.d/legendaryos-terminal.sh" "$HERE/etc/profile.d/legendaryos-terminal.sh" >> "$HOME/.bashrc"
fi
printf 'legendaryos-terminal.desktop\norg.wezfurlong.wezterm.desktop\n' > "${XDG_CONFIG_HOME:-$HOME/.config}/xdg-terminals.list"
if command -v kwriteconfig6 >/dev/null; then
  kwriteconfig6 --file kdeglobals --group General --key TerminalApplication wezterm
  kwriteconfig6 --file kdeglobals --group General --key TerminalService org.wezfurlong.wezterm.desktop
fi
command -v update-desktop-database >/dev/null && update-desktop-database "$SHARE/applications" || true
command -v wezterm >/dev/null || echo "UWAGA: nie znaleziono 'wezterm' - zainstaluj: flatpak install flathub org.wezfurlong.wezterm  (albo rpm-ostree install wezterm)"
echo "==> gotowe. Czcionki PxDE (Press Start 2P) sa w paczce PxDE-Look/share/fonts."
