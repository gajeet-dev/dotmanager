# dotmanager

Personal Arch Linux + Hyprland dotfiles (Gruvbox Dark), managed with GNU Stow
and a small Python CLI (`main.py`) covering package installation, dotfile
symlinking, system setup steps, and restic/rclone backups.

## Fresh install

Assumes a working Arch Linux + Hyprland session already logged in (this repo
doesn't bootstrap the OS or window manager itself), and `yay` installed for
AUR packages.

```sh
git clone <this-repo> ~/Projects/dotmanager
cd ~/Projects/dotmanager

# 1. Python deps (stdlib + click; `uv sync` sets up the .venv).
uv sync

# 2. Packages (pacman + AUR + Flatpak, from packages.json)
uv run python3 main.py install all          # or `essentials` for a faster subset

# 3. Symlink every dotfiles/* package into $HOME
uv run python3 main.py stow stow all
# Log out and back in (or restart Hyprland) once after this -- Hyprland only
# exports environment.lua's env vars (QT_QPA_PLATFORMTHEME, XCURSOR_THEME,
# ...) at compositor startup, so anything stowed after it was already
# running won't take effect until the next start.

# 4. One-time system & theming setup
uv run python3 main.py setup gtk_theme      # installs Gruvbox-Dark GTK theme to /usr/share/themes
uv run python3 main.py setup cursor_theme   # installs Bibata-Rainbow-Modern cursor theme
uv run python3 main.py setup icon_theme     # installs orange folder symlinks into Papirus-Dark
uv run python3 main.py setup nwg_look       # applies GTK/icon/cursor gsettings + exports configs
uv run python3 main.py setup qt_theme       # configures kdeglobals + hyprqt6engine for Gruvbox Dark
uv run python3 main.py setup claude_theme   # installs Gruvbox Dark theme for Claude Code CLI
uv run python3 main.py setup fish           # sets fish as default shell + applies Gruvbox Dark
```

## Everyday use

```sh
uv run python3 main.py stow restow <pkg>     # re-link a package after editing dotfiles/<pkg>/
uv run python3 main.py manage add <pkg>      # add a package to packages.json (name | name/aur | name/flatpak)
```

## Layout

- `dotfiles/<package>/` -- one GNU Stow package per app, mirroring `$HOME`'s
  structure under each (e.g. `dotfiles/kitty/.config/kitty/...`). All app
  color configs (kitty, waybar, rofi, swaync, lsd, yazi, kvantum, nvim,
  herdr, fish, ghostty, hypr) live statically inside their own stow package.
- `core/setups/` -- one-time setup routines (`main.py setup <name>`) for
  system-level assets (`gtk_theme`, `cursor_theme`, `icon_theme`, `sddm`,
  `docker`, `fstab`) and in-place user configs (`nwg_look`, `qt_theme`,
  `claude_theme`, `fish`).
- `assets/` -- bundled archives used by `core/setups/` (`gtk-themes/`,
  `icon-themes/`, `cursor-themes/`).
