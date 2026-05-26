# Backupper

Small Bash launcher for running named backup targets from the `targets/` folder.

## Configuration

Create a `.env` file from `.env.example` and set `BACKUPS_LOCATION`:

```bash
BACKUPS_LOCATION=backups
AJVN_SERVER_CONNECTION=root@your.server.ip
AJVN_SSH_KEY_PATH=keys/ajvn-hetzner
```

`backupper.sh` loads `.env` before running a target and exports these values. Targets run from the project folder, so `BACKUPS_LOCATION=backups` becomes a `backups/` directory in the root of this project.

## Usage

From this folder:

```bash
./backupper.sh myserver
```

If this folder or script is on your `PATH`, you can run:

```bash
backupper.sh myserver
```

That runs:

```bash
targets/myserver.sh
```

Any extra arguments are passed to the target script:

```bash
./backupper.sh myserver --dry-run
```

## Adding a Target

Create a script in `targets/` using the target name plus `.sh`:

```bash
targets/myserver.sh
```

Example target:

```bash
#!/usr/bin/env bash
set -euo pipefail

backup_dir="$BACKUPS_LOCATION/myserver"
mkdir -p "$backup_dir"

ssh -i "$AJVN_SSH_KEY_PATH" "$AJVN_SERVER_CONNECTION" "echo connected"
echo "Running backup for myserver into $backup_dir"
```

Then run it with:

```bash
./backupper.sh myserver
```

## Listing Targets

Run the launcher without arguments, or with `--help`:

```bash
./backupper.sh --help
```

Target names may contain letters, numbers, dots, underscores, and dashes.
