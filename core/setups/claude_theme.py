"""Install and activate the Gruvbox Dark custom theme for Claude Code CLI."""

import json
from pathlib import Path

THEMES_DIR = Path.home() / ".claude" / "themes"
THEME_FILE = THEMES_DIR / "dotmanager.json"
SETTINGS_FILE = Path.home() / ".claude" / "settings.json"

PALETTE = {
    "base": "dark",
    "bg": "#282828",
    "fg": "#ebdbb2",
    "accent": "#d79921",
    "muted": "#7c6f64",
    "red": "#fb4934",
    "green": "#b8bb26",
    "yellow": "#fabd2f",
    "blue": "#83a598",
    "purple": "#d3869b",
    "cyan": "#8ec07c",
    "orange": "#fe8019",
    "selection_bg": "#504945",
}


def _mix(hex_a: str, hex_b: str, fraction: float) -> str:
    """hex_a blended `fraction` of the way toward hex_b."""
    a = [int(hex_a[i : i + 2], 16) for i in (1, 3, 5)]
    b = [int(hex_b[i : i + 2], 16) for i in (1, 3, 5)]
    mixed = [round(x + (y - x) * fraction) for x, y in zip(a, b)]
    return "#" + "".join(f"{v:02x}" for v in mixed)


def _build_overrides(p: dict) -> dict:
    bg, fg, accent, muted = p["bg"], p["fg"], p["accent"], p["muted"]
    red, green, yellow, blue = p["red"], p["green"], p["yellow"], p["blue"]
    purple, cyan, orange = p["purple"], p["cyan"], p["orange"]

    return {
        "claude": accent,
        "claudeShimmer": _mix(accent, fg, 0.35),
        "text": fg,
        "inverseText": bg,
        "inactive": _mix(fg, bg, 0.40),
        "inactiveShimmer": _mix(fg, bg, 0.25),
        "subtle": muted,
        "suggestion": cyan,
        "remember": yellow,
        "success": green,
        "error": red,
        "warning": yellow,
        "warningShimmer": _mix(yellow, fg, 0.35),
        "merged": purple,
        "promptBorder": accent,
        "promptBorderShimmer": _mix(accent, fg, 0.35),
        "permission": blue,
        "permissionShimmer": _mix(blue, fg, 0.35),
        "planMode": cyan,
        "autoAccept": yellow,
        "autoAcceptShimmer": _mix(yellow, fg, 0.35),
        "skill": yellow,
        "bashBorder": yellow,
        "ide": cyan,
        "fastMode": accent,
        "fastModeShimmer": _mix(accent, fg, 0.35),
        "diffAdded": _mix(bg, green, 0.15),
        "diffRemoved": _mix(bg, red, 0.15),
        "diffAddedDimmed": _mix(bg, green, 0.08),
        "diffRemovedDimmed": _mix(bg, red, 0.08),
        "diffAddedWord": _mix(bg, green, 0.32),
        "diffRemovedWord": _mix(bg, red, 0.32),
        "userMessageBackground": _mix(bg, fg, 0.06),
        "userMessageBackgroundHover": _mix(bg, fg, 0.10),
        "bashMessageBackgroundColor": _mix(bg, fg, 0.06),
        "memoryBackgroundColor": _mix(bg, fg, 0.06),
        "selectionBg": p["selection_bg"],
        "rate_limit_fill": accent,
        "rate_limit_empty": _mix(bg, fg, 0.20),
        "briefLabelYou": yellow,
        "briefLabelClaude": accent,
        "red_FOR_SUBAGENTS_ONLY": red,
        "blue_FOR_SUBAGENTS_ONLY": blue,
        "green_FOR_SUBAGENTS_ONLY": green,
        "yellow_FOR_SUBAGENTS_ONLY": yellow,
        "purple_FOR_SUBAGENTS_ONLY": purple,
        "orange_FOR_SUBAGENTS_ONLY": orange,
        "pink_FOR_SUBAGENTS_ONLY": purple,
        "cyan_FOR_SUBAGENTS_ONLY": cyan,
    }


def setup() -> None:
    print(f"Writing Gruvbox Dark theme to {THEME_FILE}...")
    THEMES_DIR.mkdir(parents=True, exist_ok=True)
    THEME_FILE.write_text(
        json.dumps(
            {
                "name": "dotmanager",
                "base": PALETTE["base"],
                "overrides": _build_overrides(PALETTE),
            },
            indent=2,
        )
        + "\n"
    )

    settings = {}
    if SETTINGS_FILE.exists():
        try:
            settings = json.loads(SETTINGS_FILE.read_text())
        except json.JSONDecodeError:
            print(f"{SETTINGS_FILE} has invalid JSON, leaving theme selection alone")
            return

    if settings.get("theme") != "custom:dotmanager":
        settings["theme"] = "custom:dotmanager"
        SETTINGS_FILE.write_text(json.dumps(settings, indent=2) + "\n")
    print("Done.")
