#!/usr/bin/env bash
set -euo pipefail

env_file=${XDG_CONFIG_HOME:-$HOME/.config}/zsh/private.env
umask 077
mkdir -p -- "${env_file%/*}"
if [[ -L $env_file || ( -e $env_file && ! -f $env_file ) ]]; then
    printf 'Expected a regular file at %s\n' "$env_file" >&2
    exit 1
fi
touch -a -- "$env_file"
chmod 600 -- "$env_file"
printf 'Edit %s, then open a new Zsh terminal.\n' "$env_file"
