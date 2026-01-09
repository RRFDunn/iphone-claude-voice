#!/bin/bash

# WSL Setup Script for tmux, mosh, and Claude Code
# Run this inside WSL (Ubuntu)

set -e

echo "========================================"
echo "  WSL Setup for Claude Terminal"
echo "========================================"
echo ""

# Update package lists
echo "[1/5] Updating package lists..."
sudo apt update

# Install tmux
echo ""
echo "[2/5] Installing tmux..."
sudo apt install -y tmux

# Install mosh
echo ""
echo "[3/5] Installing mosh..."
sudo apt install -y mosh

# Install Node.js (for Claude Code)
echo ""
echo "[4/5] Installing Node.js..."
if command -v node &> /dev/null; then
    echo "      Node.js already installed: $(node --version)"
else
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
    sudo apt install -y nodejs
    echo "      Node.js installed: $(node --version)"
fi

# Install Claude Code
echo ""
echo "[5/5] Installing Claude Code..."
if command -v claude &> /dev/null; then
    echo "      Claude Code already installed"
else
    sudo npm install -g @anthropic-ai/claude-code
    echo "      Claude Code installed"
fi

# Create helper scripts
echo ""
echo "Creating helper scripts..."

# Claude session script
cat > ~/claude-session.sh << 'EOF'
#!/bin/bash
SESSION="claude"

# Check if session exists
if tmux has-session -t $SESSION 2>/dev/null; then
    echo "Attaching to existing Claude session..."
    tmux attach -t $SESSION
else
    echo "Starting new Claude session..."
    tmux new-session -s $SESSION
fi
EOF
chmod +x ~/claude-session.sh

# Quick tmux reference
cat > ~/tmux-help.txt << 'EOF'
TMUX Quick Reference
====================

Start/Resume Claude:  ~/claude-session.sh

Detach (keep running): Ctrl+B, then D
Kill session:          tmux kill-session -t claude
List sessions:         tmux ls

Inside tmux:
  New window:          Ctrl+B, then C
  Next window:         Ctrl+B, then N
  Previous window:     Ctrl+B, then P
  Split horizontal:    Ctrl+B, then "
  Split vertical:      Ctrl+B, then %
  Switch panes:        Ctrl+B, then arrow keys
  Scroll mode:         Ctrl+B, then [  (exit with Q)
EOF

echo ""
echo "========================================"
echo "  Setup Complete!"
echo "========================================"
echo ""
echo "Installed:"
echo "  - tmux $(tmux -V)"
echo "  - mosh $(mosh --version 2>&1 | head -1)"
echo "  - node $(node --version)"
echo "  - claude (Claude Code)"
echo ""
echo "Quick start:"
echo "  ~/claude-session.sh   - Start or resume Claude in tmux"
echo "  cat ~/tmux-help.txt   - Show tmux commands"
echo ""
echo "From Windows SSH, type 'wsl' to enter this environment."
echo ""
