# tmux Session Persistence Setup

tmux lets you keep Claude sessions alive even when you disconnect. If your phone connection drops, you just reconnect and resume exactly where you left off.

## Why tmux?

- **Session survives disconnection** - phone dies, WiFi switches, no problem
- **Multiple sessions** - run different Claude projects in parallel
- **Detach/reattach** - close Termius, come back later, session is still there
- **Split panes** - run Claude + other commands side by side

## Windows Limitation

tmux doesn't run natively on Windows. You have two options:

### Option A: Use WSL (Recommended)

WSL (Windows Subsystem for Linux) gives you a full Linux environment where tmux works perfectly.

#### Install WSL:

1. Open PowerShell as Administrator
2. Run:
   ```powershell
   wsl --install
   ```
3. Restart your computer
4. Ubuntu will launch and ask you to create a username/password

#### Install tmux in WSL:

```bash
sudo apt update
sudo apt install tmux -y
```

#### Install Claude Code in WSL:

```bash
# Install Node.js
curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
sudo apt install nodejs -y

# Install Claude Code
npm install -g @anthropic-ai/claude-code
```

#### SSH directly into WSL:

You can configure SSH to drop you directly into WSL:

1. Edit `C:\Users\pepel\.ssh\authorized_keys` or your SSH config
2. Or simply run `wsl` after connecting via SSH

### Option B: Connect to WSL from Termius

After SSHing into Windows, just type `wsl` to enter the Linux environment.

---

## Using tmux

### Basic Commands

```bash
# Start a new named session
tmux new -s claude

# Run Claude inside
claude

# Detach (keeps running): Press Ctrl+B, then D

# List sessions
tmux ls

# Reattach to session
tmux attach -t claude

# Kill a session
tmux kill-session -t claude
```

### tmux Cheat Sheet

| Action | Keys |
|--------|------|
| Detach from session | `Ctrl+B`, then `D` |
| New window | `Ctrl+B`, then `C` |
| Next window | `Ctrl+B`, then `N` |
| Previous window | `Ctrl+B`, then `P` |
| Split horizontal | `Ctrl+B`, then `"` |
| Split vertical | `Ctrl+B`, then `%` |
| Switch panes | `Ctrl+B`, then arrow keys |
| Scroll mode | `Ctrl+B`, then `[` (exit with `q`) |

---

## Automated Session Script (for WSL)

Create this script in WSL at `~/claude-session.sh`:

```bash
#!/bin/bash

SESSION="claude"

# Check if session exists
tmux has-session -t $SESSION 2>/dev/null

if [ $? != 0 ]; then
    # Create new session with Claude
    tmux new-session -d -s $SESSION
    tmux send-keys -t $SESSION 'claude' Enter
    echo "Created new Claude session"
fi

# Attach to session
tmux attach -t $SESSION
```

Make it executable:
```bash
chmod +x ~/claude-session.sh
```

Now just run `~/claude-session.sh` and it will either create a new session or attach to existing one.

---

## Workflow from iPhone

1. Open Termius
2. Connect to your PC (100.67.100.111)
3. Type `wsl` to enter Linux environment
4. Run `~/claude-session.sh` to start/resume Claude
5. Work with Claude...
6. When done: `Ctrl+B`, then `D` to detach
7. Close Termius - session keeps running!
8. Later: reconnect, `wsl`, `tmux attach -t claude` - you're back!
