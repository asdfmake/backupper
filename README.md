# Backupper

Small Bash launcher for running named backup targets from the `targets/` folder.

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

echo "Running backup for myserver"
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
