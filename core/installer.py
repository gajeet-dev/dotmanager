import sys

from config import AUR_HELPER
from core import shell, store


def _validate_optional(data: dict) -> None:
    all_known = set(data["official"]) | set(data["aur"]) | set(data["flatpak"])
    unknown = set(data["optional"]) - all_known
    if unknown:
        print(
            f"Warning: optional package(s) not found in official/aur/flatpak: {', '.join(sorted(unknown))}",
            file=sys.stderr,
        )


def install_official(pkgs: list[str]) -> None:
    if not pkgs:
        return
    shell.run(["sudo", "pacman", "-Syu", "--needed", *pkgs])


def install_aur(pkgs: list[str]) -> None:
    if not pkgs:
        return
    shell.run(
        [
            AUR_HELPER,
            "-Syu",
            "--noconfirm",
            "--needed",
            "--answerdiff",
            "None",
            "--answerclean",
            "NotInstalled",
            *pkgs,
        ]
    )


def install_flatpak(pkgs: list[str]) -> None:
    if not pkgs:
        return
    shell.run(["flatpak", "install", "-y", "flathub", *pkgs])


def install_all() -> None:
    data = store.load()
    install_official(data["official"])
    install_aur(data["aur"])
    install_flatpak(data["flatpak"])


def install_core() -> None:
    data = store.load()
    _validate_optional(data)
    optional_set = set(data["optional"])
    install_official([p for p in data["official"] if p not in optional_set])
    install_aur([p for p in data["aur"] if p not in optional_set])
    install_flatpak([p for p in data["flatpak"] if p not in optional_set])
