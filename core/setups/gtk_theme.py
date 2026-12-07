import zipfile
from pathlib import Path

from core import shell

# Bundled instead of pulled from AUR: Gruvbox-Dark doesn't get updates upstream,
# so unzipping the bundled archive is fast and reproducible.
ARCHIVE = (
    Path(__file__).resolve().parent.parent.parent
    / "assets"
    / "gtk-themes"
    / "Gruvbox-Dark.zip"
)
TARGET_DIR = Path("/usr/share/themes")


def setup() -> None:
    if not ARCHIVE.exists():
        print(f"GTK theme archive not found at '{ARCHIVE}'.")
        return

    with zipfile.ZipFile(ARCHIVE) as zf:
        variants = sorted({name.split("/")[0] for name in zf.namelist()})

    shell.run(["sudo", "mkdir", "-p", str(TARGET_DIR)])
    print(f"Extracting '{ARCHIVE.name}' to '{TARGET_DIR}' (sudo)...")
    shell.run(["sudo", "unzip", "-o", "-q", str(ARCHIVE), "-d", str(TARGET_DIR)])

    print(f"Installed {len(variants)} variant(s):")
    for v in variants:
        print(f"  {v}")
