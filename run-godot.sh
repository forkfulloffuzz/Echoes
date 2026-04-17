#!/bin/bash

# Godot Runner Script for Echoes
# Usage: ./run-godot.sh [command]
# Commands: run, check, build, help

GODOT_BIN="${GODOT_BIN:-godot}"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

case "${1:-run}" in
  run)
    echo "🎮 Running Echoes in editor..."
    "$GODOT_BIN" --path "$PROJECT_DIR"
    ;;

  check)
    echo "✅ Checking GDScript syntax..."
    "$GODOT_BIN" --path "$PROJECT_DIR" --script res://tools/syntax_check.gd
    ;;

  play)
    echo "▶️  Playing the game..."
    "$GODOT_BIN" --path "$PROJECT_DIR" --play-scene
    ;;

  build)
    echo "🏗️  Building project..."
    "$GODOT_BIN" --path "$PROJECT_DIR" --export-debug "Linux/X11" "builds/echoes-debug"
    ;;

  headless)
    echo "🖥️  Running in headless mode (no GUI)..."
    "$GODOT_BIN" --path "$PROJECT_DIR" --headless --play-scene
    ;;

  help)
    cat << EOF
Echoes Godot Runner
===================

Usage: ./run-godot.sh [command]

Commands:
  run       - Open project in Godot editor (default)
  play      - Run the game in editor play mode
  check     - Check GDScript syntax for errors
  build     - Export debug build to builds/ folder
  headless  - Run game headless (no window, good for CI)
  help      - Show this help message

Examples:
  ./run-godot.sh              # Opens editor
  ./run-godot.sh play         # Runs the game
  ./run-godot.sh check        # Checks for errors
  ./run-godot.sh build        # Creates debug build

Environment:
  Set GODOT_BIN to specify custom Godot executable:
    export GODOT_BIN=/path/to/godot
    ./run-godot.sh run
EOF
    ;;

  *)
    echo "❌ Unknown command: $1"
    echo "Run './run-godot.sh help' for usage"
    exit 1
    ;;
esac
