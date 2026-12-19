#!/usr/bin/env bash
# Usage: bash stow_packages.sh STOW_DIR TARGET [--simulate] [--no-folding] PACKAGE...
set -euo pipefail
stow_dir=$(realpath -- "$1")
target=$(realpath -- "$2")
shift 2

# Stow reads options from both the working directory and the user's .stowrc.
# Isolate just the Stow process so --adopt cannot overwrite tracked files.
stow_home=$(mktemp -d)
trap 'rmdir -- "$stow_home"' EXIT
cd "$stow_home"
env HOME="$stow_home" stow -vv --dir="$stow_dir" --target="$target" "$@"
