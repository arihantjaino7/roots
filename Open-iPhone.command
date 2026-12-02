#!/bin/bash
set -e
cd "$(dirname "$0")"
if ! command -v python3 >/dev/null 2>&1; then
  echo 'Python 3 is needed for the interactive preview. See EASY-START.txt.'
  echo 'You can open START-HERE.html to view the screenshots immediately.'
  read -r -p 'Press Enter to close.'
  exit 1
fi
exec python3 tools/serve_preview.py --port 0 --iphone --open
