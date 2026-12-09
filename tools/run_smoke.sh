#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${GODOT:-godot}"
cd "$ROOT"
"$GODOT" --headless --path "$ROOT" --import --quit >/dev/null
"$GODOT" --headless --path "$ROOT" res://tests/SmokeTest.tscn
echo "user data: ${HOME}/.local/share/godot/app_userdata/The Lake Cabin/"
