"""Fresh-machine bootstrap: restore rclone config from Bitwarden, init, and restore all."""

from pathlib import Path

from config import BW_RCLONE_CONFIG_ITEM_NAME, RCLONE_CONFIG_PATH
from core import shell

from .check import bw_unlocked, missing_tool_message, require_ready, unlock_bw_message
from .restore import restore
from .run import init


def _ensure_rclone_config() -> bool:
    """Pull rclone.conf from Bitwarden secure note if missing; return True if present."""
    conf_path = Path(RCLONE_CONFIG_PATH).expanduser()
    if conf_path.exists():
        print(f"[ok]   {conf_path} already exists, leaving it as-is")
        return True

    note = shell.run_capture(
        ["bw", "get", "notes", BW_RCLONE_CONFIG_ITEM_NAME], check=False
    )
    if note.returncode != 0 or not note.stdout.strip():
        print(
            f"[MISSING] No Bitwarden secure note named '{BW_RCLONE_CONFIG_ITEM_NAME}'.\n"
            "          One-time setup: run 'rclone authorize \"dropbox\"' on any device\n"
            "          with a browser (e.g. your phone), finish 'rclone config' on this\n"
            "          machine, then save ~/.config/rclone/rclone.conf's contents as a\n"
            "          Bitwarden secure note under that exact name."
        )
        return False

    conf_path.parent.mkdir(parents=True, exist_ok=True)
    conf_path.write_text(note.stdout)
    conf_path.chmod(0o600)
    print(f"[ok]   restored rclone config to {conf_path}")
    return True


def bootstrap() -> None:
    """Bootstrap a freshly installed machine from Bitwarden + restic/rclone."""
    if not shell.command_exists("bw"):
        print(missing_tool_message("bitwarden-cli (bw)", "bitwarden-cli/aur"))
        return

    if not bw_unlocked():
        print(
            unlock_bw_message("Bitwarden vault isn't unlocked yet. Run:")
            + "\nthen re-run 'backup bootstrap'."
        )
        return

    if not _ensure_rclone_config():
        return

    if not require_ready("re-running 'backup bootstrap'"):
        return

    init()
    print("\nRestoring every configured target to its original location...")
    restore(all_targets=True, original=True)
    print("\nDone.")
