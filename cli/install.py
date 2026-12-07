import click

from core import installer


@click.command(
    name="install",
    help="Install packages",
    context_settings={"help_option_names": ["-h", "--help"]},
)
@click.argument(
    "scope",
    type=click.Choice(["all", "core"], case_sensitive=False),
)
def install_cmd(scope: str) -> None:
    """Install packages by scope ('all' or 'core')."""
    if scope.lower() == "all":
        installer.install_all()
    elif scope.lower() == "core":
        installer.install_core()
