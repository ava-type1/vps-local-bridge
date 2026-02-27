#!/usr/bin/env bash
# Creates a context-aware agent launcher on the local Mac.
# Run this FROM the Mac (or via: ssh mac "bash -s" < create-launcher.sh)

set -e

LAUNCHER="$HOME/bin/agent"
mkdir -p "$HOME/bin"

cat > "$LAUNCHER" << 'SCRIPT'
#!/usr/bin/env bash
# Agent launcher — starts or reattaches a named screen session.
# Usage:
#   agent              → default session, stays in current directory
#   agent myproject    → named session, cds to ~/Projects/myproject if it exists

SESSION="${1:-default}"
PROJECT_DIR="$HOME/Projects/$SESSION"

# Build the startup command
if [ "$SESSION" != "default" ] && [ -d "$PROJECT_DIR" ]; then
    STARTUP="cd '$PROJECT_DIR' && exec \$SHELL"
else
    STARTUP="exec \$SHELL"
fi

# Reattach if session exists, otherwise create it
if screen -list | grep -q "\.${SESSION}[[:space:]]"; then
    echo "Reattaching to session: $SESSION"
    screen -r "$SESSION"
else
    echo "Starting new session: $SESSION"
    screen -S "$SESSION" bash -c "$STARTUP"
fi
SCRIPT

chmod +x "$LAUNCHER"

# Ensure ~/bin is in PATH
if ! echo "$PATH" | grep -q "$HOME/bin"; then
    SHELL_RC="$HOME/.zshrc"
    [ -f "$HOME/.bashrc" ] && SHELL_RC="$HOME/.bashrc"
    echo 'export PATH="$HOME/bin:$PATH"' >> "$SHELL_RC"
    echo "Added ~/bin to PATH in $SHELL_RC — restart your shell or run: source $SHELL_RC"
fi

echo "Launcher created at: $LAUNCHER"
echo "Usage: agent [session-name]"
