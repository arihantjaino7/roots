#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

export PUB_CACHE="$PWD/.tooling/pub-cache"
export FLUTTER_SUPPRESS_ANALYTICS=true
export XDG_CONFIG_HOME="$PWD/.tooling/config"

action="${1:-preview}"
if [ "$#" -gt 0 ]; then shift; fi
if [ "$action" = preview ]; then
  exec python3 tools/serve_preview.py "$@"
fi

if [ -x .tooling/flutter/bin/flutter ]; then
  flutter_bin="$PWD/.tooling/flutter/bin/flutter"
elif [ -n "${FLUTTER_ROOT:-}" ] && [ -x "$FLUTTER_ROOT/bin/flutter" ]; then
  flutter_bin="$FLUTTER_ROOT/bin/flutter"
elif command -v flutter >/dev/null 2>&1; then
  flutter_bin="$(command -v flutter)"
else
  echo 'Flutter missing. Install the SDK in .tooling/flutter or set FLUTTER_ROOT.' >&2
  exit 1
fi
export PATH="$(dirname "$flutter_bin"):$PATH"

case "$action" in
  get) exec "$flutter_bin" --no-version-check pub get --enforce-lockfile "$@" ;;
  check) exec "$flutter_bin" --no-version-check analyze --no-pub "$@" ;;
  test) exec "$flutter_bin" --no-version-check test --no-pub test/ "$@" ;;
  dev) exec "$flutter_bin" --no-version-check run -d web-server --web-hostname 127.0.0.1 --web-port 5174 "$@" ;;
  doctor) exec "$flutter_bin" --no-version-check doctor "$@" ;;
  *) exec "$flutter_bin" --no-version-check "$action" "$@" ;;
esac
