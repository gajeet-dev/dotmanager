"""Install baked orange folder icon symlinks into Papirus-Dark."""

from pathlib import Path

from core import shell

ARCHIVE = (
    Path(__file__).resolve().parent.parent.parent
    / "assets"
    / "icon-themes"
    / "orange__Papirus-Dark.tar"
)
ICON_THEME_DIR = Path("/usr/share/icons/Papirus-Dark")


def setup() -> None:
    if not ARCHIVE.exists():
        print(f"Icon accent archive not found at '{ARCHIVE}'.")
        return

    if not ICON_THEME_DIR.exists():
        print(
            f"Base icon theme not found at {ICON_THEME_DIR}.\n"
            "Install it first, e.g.: sudo pacman -S --needed papirus-icon-theme"
        )
        return

    print(f"Extracting orange folder symlinks for Papirus-Dark to '/' (sudo)...")
    shell.run(["sudo", "tar", "-xf", str(ARCHIVE), "-C", "/"])

    print(f"Refreshing icon cache for {ICON_THEME_DIR}...")
    shell.run(["sudo", "gtk-update-icon-cache", "-qf", str(ICON_THEME_DIR)])
    print("Done.")
