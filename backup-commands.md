# dotmanager `backup` command reference

Encrypted backup & sync via `restic` (encryption, dedup, snapshots) + `rclone`
(transport to Dropbox), with credentials pulled automatically from `bw`
(Bitwarden CLI, once unlocked via `export BW_SESSION="$(bw unlock --raw)"`).

---

## `backup add`
Registers a folder as a backup target under a short name.

```sh
uv run python3 main.py backup add zen-profile ~/.zen
uv run python3 main.py backup add pictures ~/Pictures
uv run python3 main.py backup add projects ~/Projects
```

## `backup remove`
Drops a target from the list (does not touch any existing backed-up snapshots).

```sh
uv run python3 main.py backup remove pictures
```

## `backup list`
Prints every currently configured target and its path.

```sh
uv run python3 main.py backup list
```

## `backup check`
Verifies `restic`, `rclone` remote (`dropbox`), and unlocked Bitwarden (`bw`) before running remote operations.

```sh
uv run python3 main.py backup check
```

## `backup init`
Initializes the restic repository on Dropbox; idempotent.

```sh
uv run python3 main.py backup init
```

## `backup bootstrap`
Fresh-machine setup: pulls `rclone.conf` from Bitwarden, runs `init`, and restores every configured target to its original path.

```sh
uv run python3 main.py backup bootstrap
```

## `backup run`
Backs up the given target(s) — or all configured targets — each as its own tagged snapshot.

```sh
uv run python3 main.py backup run
uv run python3 main.py backup run zen-profile
uv run python3 main.py backup run zen-profile projects
```

## `backup du`
Shows raw local disk usage per target (no `restic`/`rclone`, no exclusions).

```sh
uv run python3 main.py backup du
uv run python3 main.py backup du projects --depth 2
uv run python3 main.py backup du projects --depth 2 --path dotmanager/
```

## `backup preview`
Shows what `backup run` would include right now after `backup_excludes.txt`, offline, using a local scratch repo.

```sh
uv run python3 main.py backup preview
uv run python3 main.py backup preview projects --depth 2
uv run python3 main.py backup preview projects --path dotmanager/
```

## `backup changes`
Shows new and modified files compared to each target's latest remote snapshot.

```sh
uv run python3 main.py backup changes
uv run python3 main.py backup changes projects --path dotmanager/
```

## `backup snapshots` & `backup stats`
Lists snapshots or shows actual post-dedup/post-compression storage used on Dropbox.

```sh
uv run python3 main.py backup snapshots
uv run python3 main.py backup stats
```

## `backup restore`
Restores into `~/restic-restore/` by default, or directly to original paths with `--original`.

```sh
uv run python3 main.py backup restore zen-profile
uv run python3 main.py backup restore zen-profile --original
uv run python3 main.py backup restore --all
uv run python3 main.py backup restore --all --original
uv run python3 main.py backup restore --snapshot 9be6be21
```

## `backup forget`
Drops older snapshots per tag and prunes unreferenced data, or wipes all snapshots for one tag with `--tag`.

```sh
uv run python3 main.py backup forget
uv run python3 main.py backup forget --keep-last 3
uv run python3 main.py backup forget --tag projects
```
