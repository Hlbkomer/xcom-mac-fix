#!/bin/bash
# XCOM Mac Fix Mach9 desktop launcher.
if "$HOME/Library/Application Support/XCOM Mac Fix Mach9/play.sh" "$@"; then
  exit 0
else
  code=$?
  if [[ -t 0 && "$code" != 130 ]]; then read -r -p 'Press Enter to close. ' _; fi
  exit "$code"
fi
