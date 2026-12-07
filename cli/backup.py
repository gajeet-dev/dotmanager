import sys

import click

from core import backup

_HELP_CTX = {"help_option_names": ["-h", "--help"]}


def _parse_paths(paths: tuple[str, ...]) -> list[str] | None:
    if not paths:
        return None
    res: list[str] = []
    for p in paths:
        res.extend(p.split())
    return res or None


def _target_list(targets: tuple[str, ...]) -> list[str]:
    return list(targets) if targets else ["all"]


@click.group(
    name="backup",
    help="Encrypted backup via restic + rclone",
    context_settings=_HELP_CTX,
)
def backup_group() -> None:
    pass


@backup_group.command(
    name="add",
    help="Add a folder to the backup target list",
    context_settings=_HELP_CTX,
)
@click.argument("name")
@click.argument("path")
def add(name: str, path: str) -> None:
    try:
        backup.targets.add(name, path)
    except ValueError as e:
        click.echo(f"Error: {e}", err=True)
        sys.exit(1)


@backup_group.command(
    name="remove",
    help="Remove a target by name",
    context_settings=_HELP_CTX,
)
@click.argument("name")
def remove(name: str) -> None:
    backup.targets.remove(name)


@backup_group.command(
    name="list",
    help="List configured backup targets",
    context_settings=_HELP_CTX,
)
def list_targets() -> None:
    targets = backup.targets.load()
    if not targets:
        click.echo("No backup targets configured.")
    for t in targets:
        click.echo(f"  {t['name']:<15} {t['path']}")


@backup_group.command(
    name="check",
    help="Verify restic/rclone/bw prerequisites",
    context_settings=_HELP_CTX,
)
def check() -> None:
    backup.check()


@backup_group.command(
    name="init",
    help="Initialize the restic repository (idempotent)",
    context_settings=_HELP_CTX,
)
def init() -> None:
    backup.init()


@backup_group.command(
    name="bootstrap",
    help="Fresh-machine setup: pull rclone config from Bitwarden, init, restore everything to original locations",
    context_settings=_HELP_CTX,
)
def bootstrap() -> None:
    backup.bootstrap()


@backup_group.command(
    name="run",
    help="Run a backup snapshot",
    context_settings=_HELP_CTX,
)
@click.argument("targets", nargs=-1)
def run(targets: tuple[str, ...]) -> None:
    backup.run(_target_list(targets))


@backup_group.command(
    name="du",
    help="Show size breakdown per target (no restic/rclone involved)",
    context_settings=_HELP_CTX,
)
@click.argument("targets", nargs=-1)
@click.option(
    "--depth",
    type=int,
    default=1,
    show_default=True,
    help="How many directory levels deep to break down",
)
@click.option(
    "--path",
    "paths",
    multiple=True,
    help="Restrict to specific subpath(s) within the target, e.g. --path stow-dotfiles/",
)
def du(targets: tuple[str, ...], depth: int, paths: tuple[str, ...]) -> None:
    backup.sizes(_target_list(targets), depth=depth, paths=_parse_paths(paths))


@backup_group.command(
    name="preview",
    help="Show what backup run would upload right now, AFTER exclusions, with real sizes",
    context_settings=_HELP_CTX,
)
@click.argument("targets", nargs=-1)
@click.option(
    "--depth",
    type=int,
    default=2,
    show_default=True,
    help="How many directory levels deep to break down",
)
@click.option(
    "--path",
    "paths",
    multiple=True,
    help="Restrict to specific subpath(s) within the target, e.g. --path stow-dotfiles/",
)
def preview(targets: tuple[str, ...], depth: int, paths: tuple[str, ...]) -> None:
    backup.preview(_target_list(targets), depth=depth, paths=_parse_paths(paths))


@backup_group.command(
    name="changes",
    help="Show new/changed files vs. the latest snapshot (needs Dropbox connectivity)",
    context_settings=_HELP_CTX,
)
@click.argument("targets", nargs=-1)
@click.option(
    "--path",
    "paths",
    multiple=True,
    help="Restrict to specific subpath(s) within the target",
)
def changes(targets: tuple[str, ...], paths: tuple[str, ...]) -> None:
    backup.changes(_target_list(targets), paths=_parse_paths(paths))


@backup_group.command(
    name="snapshots",
    help="List existing snapshots",
    context_settings=_HELP_CTX,
)
def snapshots() -> None:
    backup.snapshots()


@backup_group.command(
    name="stats",
    help="Show total repo size on Dropbox (post-dedup, post-compression)",
    context_settings=_HELP_CTX,
)
def stats() -> None:
    backup.stats()


@backup_group.command(
    name="forget",
    help="Drop old snapshots per target (--keep-last) or wipe all snapshots for --tag, then prune",
    context_settings=_HELP_CTX,
)
@click.option(
    "--keep-last",
    type=int,
    default=1,
    show_default=True,
    help="How many most-recent snapshots per target to keep",
)
@click.option(
    "--tag",
    default=None,
    help="Wipe ALL snapshots for this tag instead of applying --keep-last",
)
def forget(keep_last: int, tag: str | None) -> None:
    backup.forget(keep_last=keep_last, tag=tag)


@backup_group.command(
    name="restore",
    help="Restore latest snapshot for TAG (or --all / --snapshot ID) to staging or --original location",
    context_settings=_HELP_CTX,
)
@click.argument("tag", required=False)
@click.option(
    "--all",
    "all_targets",
    is_flag=True,
    help="Restore the latest snapshot of EVERY configured target",
)
@click.option(
    "--original",
    is_flag=True,
    help="Restore directly to each target's original path (overwrites existing files)",
)
@click.option(
    "--snapshot",
    "snapshot_id",
    default=None,
    help="Restore a specific snapshot ID into ~/restic-restore/<tag>-<id>",
)
def restore(
    tag: str | None, all_targets: bool, original: bool, snapshot_id: str | None
) -> None:
    if snapshot_id is not None:
        if tag is not None or all_targets or original:
            raise click.UsageError("--snapshot cannot be combined with TAG, --all, or --original.")
        backup.restore(snapshot_id=snapshot_id)
        return

    if all_targets and tag is not None:
        raise click.UsageError("Provide either TAG or --all, not both.")
    if not all_targets and tag is None:
        raise click.UsageError("Provide TAG, --all, or --snapshot ID.")

    backup.restore(tag=tag, all_targets=all_targets, original=original)
