#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
targets_dir="$script_dir/targets"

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

bash "$target_script" "${@:2}"
