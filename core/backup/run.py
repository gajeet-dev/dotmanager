"""Repository initialization and snapshot execution."""

from core import shell

from . import targets
from .check import require_ready
from .env import exclude_file, repo_url, restic_env, supports_skip_if_unchanged


def init() -> None:
    """Initialize the restic repository on the configured rclone remote (idempotent)."""
    if not require_ready("running 'backup init'"):
        return

    env = restic_env()
    probe = shell.run(["restic", "snapshots"], check=False, env=env)
    if probe.returncode == 0:
        print(f"Repo '{repo_url()}' is already initialized.")
        return

    print(f"Initializing restic repo at '{repo_url()}'...")
    shell.run(["restic", "init"], env=env)


def run(names: list[str]) -> None:
    """Back up matching targets (or all), creating one tagged snapshot per target."""
    if not require_ready("running a backup"):
        return

    matched = list(targets.iter_existing(names))
    if not matched:
        return

    excl = str(exclude_file())
    skip_flag = ["--skip-if-unchanged"] if supports_skip_if_unchanged() else []
    if not skip_flag:
        print(
            "Note: this restic version predates --skip-if-unchanged (added in 0.17) -\n"
            "      every run will create a snapshot even when nothing changed."
        )

    env = restic_env()
    for target, resolved in matched:
        # Run from inside the target directory (backing up '.') so ancestor
        # directory mtime changes don't defeat --skip-if-unchanged.
        cmd = [
            "restic",
            "backup",
            ".",
            "--tag",
            target["name"],
            "--exclude-file",
            excl,
            *skip_flag,
        ]
        shell.run(cmd, env=env, cwd=str(resolved))
