"""Install Herdr plugins tracked by dotmanager."""

import json
import sys
from pathlib import Path

from core import shell

PLUGINS_FILE = Path.home() / ".config" / "herdr" / "plugins.json"

# (plugin_id, GitHub owner/repo, pinned commit or None for default branch)
HERDR_PLUGINS: list[tuple[str, str, str | None]] = [
    (
        "vim-herdr-navigation",
        "paulbkim-dev/vim-herdr-navigation",
        "820d48f5d9c9a7dece6a4bebfa3982ec30bbfbb7",
    ),
]


def _installed_plugin_ids() -> set[str]:
    if not PLUGINS_FILE.exists():
        return set()
    try:
        data = json.loads(PLUGINS_FILE.read_text())
    except json.JSONDecodeError:
        return set()
    if not isinstance(data, list):
        return set()
    return {
        entry["plugin_id"]
        for entry in data
        if isinstance(entry, dict) and isinstance(entry.get("plugin_id"), str)
    }


def setup() -> None:
    """Install configured Herdr plugins via `herdr plugin install`."""
    if not shell.command_exists("herdr"):
        print(
            "herdr is not installed. Install it first, e.g.:\n"
            "  dotmanager install core",
            file=sys.stderr,
        )
        sys.exit(1)

    installed = _installed_plugin_ids()
    for plugin_id, repo, ref in HERDR_PLUGINS:
        if plugin_id in installed:
            print(f"Herdr plugin '{plugin_id}' is already installed; skipping.")
            continue

        print(f"Installing Herdr plugin '{plugin_id}' from '{repo}'...")
        cmd = ["herdr", "plugin", "install", "-y", repo]
        if ref:
            cmd.extend(["--ref", ref])
        shell.run(cmd)
