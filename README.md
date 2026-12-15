# LegendaryOS Terminal (WezTerm + PxDE)

Terminal LegendaryOS to **WezTerm**, nie Konsole. Konfiguracja Lua, wygląd z palety PxDE.

## Pliki
- `wezterm/wezterm.lua` - główny plik (czcionka, okno, kursor, launch menu, przełączniki)
- `wezterm/legendary/colors.lua` - paleta + ANSI
- `wezterm/legendary/keys.lua` - skróty (leader `CTRL+A`)
- `wezterm/legendary/tabbar.lua` - pasek kart na dole + pasek statusu (workspace, tryb, katalog, bateria, zegar)
- `share/applications/legendaryos-terminal.desktop`, `etc/xdg/xdg-terminals.list` - integracja z menu i domyślnym terminalem
- `etc/profile.d/legendaryos-terminal.sh` - integracja powłoki (OSC 7) i ekran powitalny z logo

## Instalacja
```bash
./install.sh                 # użytkownik: ~/.config/wezterm + terminal domyślny w KDE
sudo ./install.sh --system   # /etc/wezterm itd. (obraz LegendaryOS)
```
WezTerm: `flatpak install flathub org.wezfurlong.wezterm` lub `rpm-ostree install wezterm`.
Wymagane czcionki: Press Start 2P (w PxDE-Look), opcjonalnie JetBrains Mono i Symbols Nerd Font Mono.

## Skróty (leader = CTRL+A, 1.5 s)
| Skrót | Akcja |
|---|---|
| `leader` `\|` / `-` | podział pionowy / poziomy |
| `leader` `h j k l` (lub strzałki) | przejście między panelami |
| `leader` `r` | tryb zmiany rozmiaru (`h j k l`, Esc) |
| `leader` `z` / `x` / `q` | zoom / zamknij panel / wybór panelu |
| `leader` `c` `n` `p` `1-9` `,` | nowa karta / następna / poprzednia / numer / nazwa |
| `CTRL+SHIFT+T`, `ALT+1-9` | nowa karta, skok do karty |
| `leader` `w` / `W` / `m` | obszary robocze / nowy obszar / menu uruchamiania |
| `leader` `[` `/` `Space` | tryb kopiowania / szukanie / szybki wybór |
| `leader` `f` | pixelowa <-> czytelna czcionka |
| `leader` `b` | tapeta PxDE w tle (włącz/wyłącz) |
| `leader` `o` | pełna nieprzezroczystość |
| `CTRL +/-/0`, `F11` | rozmiar czcionki, pełny ekran |
| `CTRL+SHIFT+P` | paleta komend WezTerm |

Zmienne: `LEGENDARY_FONT_SIZE=12` (rozmiar), `LEGENDARY_WELCOME=0` (wyłącza ekran powitalny).

## Status
Składnia Lua sprawdzona, a całość uruchomiona pod atrapą API WezTerm (wczytanie, 68 skrótów, handlery statusu, kart i przełączników).
**Nie testowane w prawdziwym WezTerm**: wygląd, `window_decorations` pod KWin Wayland i zachowanie czcionki bitmapowej.
Jeśli coś zgłosi błąd: `wezterm` w terminalu albo `CTRL+SHIFT+L` (debug overlay).
