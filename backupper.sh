#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
targets_dir="$script_dir/targets"
env_file="$script_dir/.env"

trim_trailing_cr() {
  local value="${1:-}"
  printf '%s' "${value%$'\r'}"
}

usage() {
  cat <<USAGE
Usage:
  $(basename "$0") <target> [args...]

Runs targets/<target>.sh and passes along any extra arguments.

Available targets:
USAGE

  shopt -s nullglob
  local target_scripts=("$targets_dir"/*.sh)

  if ((${#target_scripts[@]} == 0)); then
    echo "  (none found in $targets_dir)"
    return
  fi

  local target_script
  for target_script in "${target_scripts[@]}"; do
    echo "  - $(basename "$target_script" .sh)"
  done
}

if (($# < 1)); then
  usage
  exit 1
fi

case "${1:-}" in
  -h|--help|help)
    usage
    exit 0
    ;;
esac

target_name="$1"

if [[ ! "$target_name" =~ ^[A-Za-z0-9._-]+$ ]]; then
  echo "Error: target name can only contain letters, numbers, dots, underscores, and dashes." >&2
  exit 1
fi

target_script="$targets_dir/$target_name.sh"

if [[ ! -f "$target_script" ]]; then
  echo "Error: target '$target_name' not found at $target_script" >&2
  echo >&2
  usage >&2
  exit 1
fi

if [[ ! -f "$env_file" ]]; then
  echo "Error: missing .env file at $env_file" >&2
  echo "Create one from .env.example and set BACKUPS_LOCATION." >&2
  exit 1
fi

set -a
# shellcheck disable=SC1090
. "$env_file"
set +a

BACKUPS_LOCATION="${BACKUPS_LOCATION:-}"
BACKUPS_LOCATION="$(trim_trailing_cr "$BACKUPS_LOCATION")"
AJVN_SERVER_CONNECTION="$(trim_trailing_cr "${AJVN_SERVER_CONNECTION:-}")"
AJVN_SSH_KEY_PATH="$(trim_trailing_cr "${AJVN_SSH_KEY_PATH:-}")"

if [[ -z "$BACKUPS_LOCATION" ]]; then
  echo "Error: BACKUPS_LOCATION must be set in $env_file" >&2
  exit 1
fi

cd "$script_dir"
mkdir -p "$BACKUPS_LOCATION"

export BACKUPS_LOCATION AJVN_SERVER_CONNECTION AJVN_SSH_KEY_PATH

bash "$target_script" "${@:2}"
