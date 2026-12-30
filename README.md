# dotmanager

Personal Arch Linux + Hyprland dotfiles (Gruvbox Dark), managed with GNU Stow
and a Python CLI (`dotmanager`), covering package installation, dotfile
symlinking, and system setup steps.

## Fresh install

Assumes a working Arch Linux + Hyprland session already logged in (this repo
doesn't bootstrap the OS or window manager itself), and `yay` installed for
AUR packages.

```sh
git clone <this-repo> ~/Projects/dotmanager
cd ~/Projects/dotmanager

# 1. Install the `dotmanager` CLI globally (editable, reads repo files in-place)
uv tool install -e .

# 2. Packages (pacman + AUR + Flatpak, from packages.json)
dotmanager install all                     # or `core` to skip optional packages

# 3. Symlink every dotfiles/* package into $HOME
dotmanager stow stow all
# Log out and back in (or restart Hyprland) once after this -- Hyprland only
# exports environment.lua's env vars (QT_QPA_PLATFORMTHEME, XCURSOR_THEME,
# ...) at compositor startup, so anything stowed after it was already
# running won't take effect until the next start.

# 4. One-time system & theming setup
dotmanager setup gtk_theme                 # installs Gruvbox-Dark GTK theme to /usr/share/themes
dotmanager setup cursor_theme              # installs Bibata-Rainbow-Modern cursor theme
dotmanager setup icon_theme                # installs orange folder symlinks into Papirus-Dark
dotmanager setup nwg_look                  # applies GTK/icon/cursor gsettings + exports configs
dotmanager setup qt_theme                  # configures kdeglobals color scheme + icons for Gruvbox Dark
dotmanager setup claude_theme              # installs Gruvbox Dark theme for Claude Code CLI
dotmanager setup fish                      # sets fish as default shell + applies Gruvbox Dark
dotmanager setup herdr                     # installs Herdr plugins (vim-herdr-navigation)
```

## Everyday use

```sh
dotmanager stow restow <pkg>               # re-link a package after editing dotfiles/<pkg>/
dotmanager manage add [--optional] <pkg>   # add a package to packages.json (name | name/aur | name/flatpak)
```

## Layout

- `dotfiles/<package>/` -- one GNU Stow package per app, mirroring `$HOME`'s
  structure under each (e.g. `dotfiles/kitty/.config/kitty/...`). All app
  color configs (kitty, waybar, rofi, swaync, lsd, yazi, kvantum, nvim,
  herdr, fish, ghostty, hypr) live statically inside their own stow package.
- `dotfiles/dot_local/.local/share/fonts/` -- manually installed fonts (stowed
  into `~/.local/share/fonts/`; run `fc-cache -fv` after adding or stowing
  fonts).
- `core/setups/` -- one-time setup routines (`main.py setup <name>`) for
  system-level assets (`gtk_theme`, `cursor_theme`, `icon_theme`, `sddm`,
  `docker`, `fstab`) and in-place user configs (`nwg_look`, `qt_theme`,
  `claude_theme`, `fish`, `herdr`).
- `assets/` -- bundled archives used by `core/setups/` (`gtk-themes/`,
  `icon-themes/`, `cursor-themes/`).
