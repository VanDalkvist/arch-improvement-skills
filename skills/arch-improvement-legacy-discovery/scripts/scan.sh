#!/bin/sh
# Read-only adapter for an existing, trusted Knip installation.
set -eu
if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
  printf '%s\n' 'usage: scan.sh ROOT [ABSOLUTE_KNIP_PATH]' >&2
  exit 64
fi
root=$1
tool=${2-}
if [ -n "$tool" ]; then
  case "$tool" in /*) ;; *) printf '%s\n' 'Knip path must be absolute' >&2; exit 64;; esac
fi
cd -- "$root" || exit 64
if [ ! -f package.json ]; then
  printf '%s\n' 'NOT_RUN: no package.json in selected root' >&2
  exit 3
fi
tool=${tool:-./node_modules/.bin/knip}
if [ ! -x "$tool" ]; then
  printf '%s\n' 'NOT_RUN: approved Knip executable unavailable' >&2
  exit 3
fi
exec "$tool" --production --reporter json
