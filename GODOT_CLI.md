# Running Godot from the Terminal

This guide explains how to run and test the Echoes project from the terminal without the GUI.

## Quick Start

```bash
# Make the script executable (one-time setup)
chmod +x run-godot.sh

# Run the game
./run-godot.sh play

# Check for syntax errors
./run-godot.sh check

# Open in editor
./run-godot.sh run
```

## Commands

### `run-godot.sh run` (default)
Opens the Godot editor with the project loaded.
```bash
./run-godot.sh run
```

### `run-godot.sh play`
Runs the game immediately in editor play mode. Great for quick testing.
```bash
./run-godot.sh play
```

### `run-godot.sh check`
Validates GDScript syntax without running the game.
```bash
./run-godot.sh check
```

### `run-godot.sh build`
Creates a debug build (useful for distribution).
```bash
./run-godot.sh build
```

### `run-godot.sh headless`
Runs the game in headless mode (no window). Useful for CI/CD pipelines.
```bash
./run-godot.sh headless
```

## Installing Godot

### Option 1: Using official binaries
1. Download from https://godotengine.org/download
2. Extract to a location in your PATH or set `GODOT_BIN`

### Option 2: Using package manager (Linux)
```bash
# Debian/Ubuntu (may not be latest version)
sudo apt install godot

# Using snap (keeps more up-to-date)
sudo snap install godot --classic
```

### Option 3: Using custom Godot binary
```bash
# Set environment variable
export GODOT_BIN=/path/to/godot
./run-godot.sh play
```

Or add it to your `.bashrc` / `.zshrc`:
```bash
export GODOT_BIN=$HOME/godot/godot
```

## Testing in Claude Code

From the Claude Code terminal, you can now:

1. **Run the game and check output:**
   ```bash
   ./run-godot.sh play
   ```

2. **Check for script errors before running:**
   ```bash
   ./run-godot.sh check
   ```

3. **Run in headless mode to verify scripts work:**
   ```bash
   timeout 30 ./run-godot.sh headless
   ```

## Troubleshooting

### "godot: command not found"
Install Godot or set `GODOT_BIN` to the correct path.

### Scripts have errors but no output
Try opening the editor to see detailed error messages:
```bash
./run-godot.sh run
```
Then check the **Output** panel (Ctrl+Shift+D).

### Permission denied
Make the script executable:
```bash
chmod +x run-godot.sh
```

## Common Workflows

### Quick test after editing
```bash
./run-godot.sh play
# Test for 30 seconds then auto-close
timeout 30 ./run-godot.sh headless
```

### Validate changes without running
```bash
./run-godot.sh check
```

### Full development cycle
```bash
./run-godot.sh run    # Edit in editor
./run-godot.sh check  # Verify syntax
./run-godot.sh play   # Test
./run-godot.sh build  # Create build
```

## Next Steps

To automate these tasks further, you can:
- Create a git pre-commit hook to run `./run-godot.sh check`
- Set up CI/CD to auto-test with `./run-godot.sh headless`
- Add custom Godot plugins for faster iteration
