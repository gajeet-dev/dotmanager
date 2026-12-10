"""Configure Qt5/Qt6/KDE theming (kdeglobals color scheme + icons + color-schemes link).

Kvantum's theme files (kvantum.kvconfig, dotmanager-gruvbox-dark/, and
dotmanager-gruvbox-dark.colors) are stowed via dotfiles/kvantum/, and
qt5ct/qt6ct configs via dotfiles/qt5ct/ and dotfiles/qt6ct/.
This setup applies the Gruvbox Dark color scheme and Papirus-Dark icon theme
into ~/.config/kdeglobals (preserving unrelated sections such as
[KFileDialog Settings]) so KDE Frameworks apps (Okular, Gwenview, etc.)
pick up the exact palette and symbolic icon foreground colors under qt6ct,
and removes any stale hyprqt6engine.conf.
"""

from pathlib import Path

KVANTUM_DIR = Path.home() / ".config" / "Kvantum"
COLOR_SCHEME_PATH = KVANTUM_DIR / "dotmanager-gruvbox-dark.colors"
KDE_COLOR_SCHEMES_DIR = Path.home() / ".local" / "share" / "color-schemes"
KDEGLOBALS = Path.home() / ".config" / "kdeglobals"
HYPRQT6ENGINE_CONF = Path.home() / ".config" / "hypr" / "hyprqt6engine.conf"
ICON_THEME = "Papirus-Dark"


def _parse_ini_entries(path: Path) -> list[tuple[str, str, str]]:
    """Return (section, key, value) tuples from an INI file preserving key case."""
    entries: list[tuple[str, str, str]] = []
    section: str | None = None
    for raw in path.read_text().splitlines():
        line = raw.strip()
        if not line or line.startswith(("#", ";")):
            continue
        if line.startswith("[") and line.endswith("]"):
            section = line[1:-1]
            continue
        if section is not None and "=" in line:
            key, value = line.split("=", 1)
            entries.append((section, key.strip(), value.strip()))
    return entries


def _apply_ini_entries(path: Path, entries: list[tuple[str, str, str]]) -> None:
    """Apply `(section, key, value)` updates to an INI file, preserving everything else."""
    lines = path.read_text().splitlines(keepends=True) if path.exists() else []

    for section, key, value in entries:
        header = f"[{section}]"
        start = next((i for i, line in enumerate(lines) if line.strip() == header), None)
        if start is None:
            if lines and not lines[-1].endswith("\n"):
                lines[-1] += "\n"
            lines += [f"\n{header}\n" if lines else f"{header}\n", f"{key}={value}\n"]
            continue

        end = len(lines)
        for i in range(start + 1, len(lines)):
            if lines[i].startswith("["):
                end = i
                break

        for i in range(start + 1, end):
            if lines[i].split("=", 1)[0].strip() == key:
                lines[i] = f"{key}={value}\n"
                break
        else:
            lines.insert(end, f"{key}={value}\n")

    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("".join(lines))


def setup() -> None:
    if not COLOR_SCHEME_PATH.exists():
        print(
            f"Color scheme not found at '{COLOR_SCHEME_PATH}'.\n"
            "Stow the 'kvantum' package first: dotmanager stow stow kvantum"
        )
        return

    entries = _parse_ini_entries(COLOR_SCHEME_PATH)
    entries.append(("Icons", "Theme", ICON_THEME))
    entries.append(("UiSettings", "ColorScheme", COLOR_SCHEME_PATH.stem))

    print(f"Applying Gruvbox Dark color scheme and [Icons] Theme={ICON_THEME} to {KDEGLOBALS}...")
    _apply_ini_entries(KDEGLOBALS, entries)

    scheme_link = KDE_COLOR_SCHEMES_DIR / COLOR_SCHEME_PATH.name
    KDE_COLOR_SCHEMES_DIR.mkdir(parents=True, exist_ok=True)
    if scheme_link.is_symlink() or scheme_link.exists():
        scheme_link.unlink()
    scheme_link.symlink_to(COLOR_SCHEME_PATH)
    print(f"Linked {scheme_link} -> {COLOR_SCHEME_PATH}")

    if HYPRQT6ENGINE_CONF.exists() or HYPRQT6ENGINE_CONF.is_symlink():
        HYPRQT6ENGINE_CONF.unlink()
        print(f"Removed stale {HYPRQT6ENGINE_CONF}")

    print("Done.")
