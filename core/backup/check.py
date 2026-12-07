"""Prerequisite verification for restic, rclone, and Bitwarden CLI."""

import sys

from config import RCLONE_REMOTE
from core import shell


def missing_tool_message(cmd: str, pkg: str) -> str:
    """Return a consistent installation hint for a missing CLI prerequisite."""
    return (
        f"[MISSING] {cmd} is not installed. Install it with:\n"
        f"          python3 main.py manage add {pkg}\n"
        f"          python3 main.py install essentials"
    )


def bw_unlocked() -> bool:
    """Return True if Bitwarden CLI reports an unlocked vault."""
    result = shell.run_capture(["bw", "status"], check=False)
    return '"status":"unlocked"' in result.stdout


def unlock_bw_message(
    prefix: str = "[MISSING] bitwarden vault isn't unlocked in this shell. Run:",
) -> str:
    """Return standard instructions for unlocking Bitwarden CLI."""
    return (
        f"{prefix}\n"
        "          bw login          (first time only on this machine)\n"
        '          export BW_SESSION="$(bw unlock --raw)"'
    )


def check() -> bool:
    """Verify restic, rclone remote, and unlocked Bitwarden vault; return True if ready."""
    ok = True

    if shell.command_exists("restic"):
        print("[ok]   restic is installed")
    else:
        print(missing_tool_message("restic", "restic"))
        ok = False

    if shell.command_exists("rclone"):
        print("[ok]   rclone is installed")
        remotes = shell.run_capture(
            ["rclone", "listremotes"], check=False
        ).stdout.split()
        if f"{RCLONE_REMOTE}:" in remotes:
            print(f"[ok]   rclone remote '{RCLONE_REMOTE}' is configured")
        else:
            print(
                f"[MISSING] rclone remote '{RCLONE_REMOTE}' is not configured.\n"
                f"          Run 'python3 main.py backup bootstrap' to restore it from\n"
                f"          Bitwarden, or 'rclone config' to authorize it fresh."
            )
            ok = False
    else:
        print(missing_tool_message("rclone", "rclone"))
        ok = False

    if shell.command_exists("bw"):
        print("[ok]   bitwarden-cli (bw) is installed")
        if bw_unlocked():
            print("[ok]   bitwarden vault is unlocked")
        else:
            print(unlock_bw_message())
            ok = False
    else:
        print(missing_tool_message("bitwarden-cli (bw)", "bitwarden-cli/aur"))
        ok = False

    return ok


def require_ready(action: str) -> bool:
    """Run `check()` and print a standardized failure message if prerequisites aren't met."""
    if check():
        return True
    print(f"\nFix the items above before {action}.", file=sys.stderr)
    return False
