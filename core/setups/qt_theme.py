"""Configure Qt6/KDE theming (kdeglobals icon theme + hyprqt6engine.conf).

Kvantum's theme files (kvantum.kvconfig, dotmanager-gruvbox-dark/, and
dotmanager-gruvbox-dark.colors) are stowed via dotfiles/kvantum/.
This setup writes the two user-specific/in-place config entries that point
KDE Frameworks and hyprqt6engine at them.
"""

from pathlib import Path

KVANTUM_DIR = Path.home() / ".config" / "Kvantum"
COLOR_SCHEME_PATH = KVANTUM_DIR / "dotmanager-gruvbox-dark.colors"
KDEGLOBALS = Path.home() / ".config" / "kdeglobals"
HYPRQT6ENGINE_CONF = Path.home() / ".config" / "hypr" / "hyprqt6engine.conf"
ICON_THEME = "Papirus-Dark"


def _set_ini_key(path: Path, section: str, key: str, value: str) -> None:
    """Ensure `key=value` under `[section]` in an INI file, preserving everything else."""
    header = f"[{section}]"
    lines = path.read_text().splitlines(keepends=True) if path.exists() else []

    start = next((i for i, line in enumerate(lines) if line.strip() == header), None)
    if start is None:
        if lines and not lines[-1].endswith("\n"):
            lines[-1] += "\n"
        lines += [f"\n{header}\n" if lines else f"{header}\n", f"{key}={value}\n"]
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("".join(lines))
        return

    end = len(lines)
    for i in range(start + 1, len(lines)):
        if lines[i].startswith("["):
            end = i
            break

    for i in range(start + 1, end):
        if lines[i].split("=", 1)[0].strip() == key:
            lines[i] = f"{key}={value}\n"
            path.write_text("".join(lines))
            return

    lines.insert(end, f"{key}={value}\n")
    path.write_text("".join(lines))


def setup() -> None:
    if not COLOR_SCHEME_PATH.exists():
        print(
            f"Color scheme not found at '{COLOR_SCHEME_PATH}'.\n"
            "Stow the 'kvantum' package first: uv run python3 main.py stow stow kvantum"
        )
        return

    print(f"Setting [Icons] Theme={ICON_THEME} in {KDEGLOBALS}...")
    _set_ini_key(KDEGLOBALS, "Icons", "Theme", ICON_THEME)

    print(f"Writing {HYPRQT6ENGINE_CONF}...")
    HYPRQT6ENGINE_CONF.parent.mkdir(parents=True, exist_ok=True)
    HYPRQT6ENGINE_CONF.write_text(
        "theme {\n"
        f"    color_scheme = {COLOR_SCHEME_PATH}\n"
        f"    icon_theme = {ICON_THEME}\n"
        "    style = kvantum\n"
        "}\n"
    )
    print("Done.")
