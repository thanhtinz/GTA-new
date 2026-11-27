#!/usr/bin/env bash
# Chay bo test Muc 2 cua SA Online Mobile (Godot headless, client project).
# Cach dung: bash tests/run_tests.sh [duong_dan_godot]
set -u
GODOT="${1:-$HOME/workspace/tools/godot/Godot_v4.4.1-stable_linux.x86_64}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
"$GODOT" --headless --path "$ROOT/client" res://tests/test_main.tscn
