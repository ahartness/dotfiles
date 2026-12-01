#!/bin/bash

# Copies a selected entry, or restores the last entry if the clipboard is empty.

set -o pipefail

if [[ ${1:-} == "--replace" ]]; then
  shift
else
  # Exit 2 when a restore is skipped so Clipboard.qml knows wl-copy never ran.
  timeout 1s wl-paste --list-types >/dev/null 2>&1
  (( $? == 1 )) || exit 2
fi

case "${1:-}" in
text)
  jq -rj '.' | wl-copy --type text/plain >/dev/null 2>&1
  ;;
image)
  mime=${2:-}
  path=${3:-}
  [[ -n $mime && -r $path ]] || exit 2
  wl-copy --type "$mime" <"$path" >/dev/null 2>&1
  ;;
*)
  exit 2
  ;;
esac
