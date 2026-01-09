# WSL Quick Setup - Run These Commands

Open a new terminal and type `wsl` to enter Ubuntu, then run these commands one by one:

## Step 1: Update packages
```bash
sudo apt update
```

## Step 2: Install tmux and mosh
```bash
sudo apt install -y tmux mosh
```

## Step 3: Install Node.js
```bash
curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
sudo apt install -y nodejs
```

## Step 4: Install Claude Code
```bash
sudo npm install -g @anthropic-ai/claude-code
```

## Step 5: Create session helper script
```bash
cat > ~/claude-session.sh << 'EOF'
#!/bin/bash
SESSION="claude"
if tmux has-session -t $SESSION 2>/dev/null; then
    echo "Attaching to existing Claude session..."
    tmux attach -t $SESSION
else
    echo "Starting new Claude session..."
    tmux new-session -s $SESSION
fi
EOF
chmod +x ~/claude-session.sh
```

## Step 6: Verify installation
```bash
tmux -V
mosh --version
node --version
claude --version
```

## Done!

Now you can use:
- `~/claude-session.sh` - Start or resume Claude in tmux
- `tmux attach -t claude` - Reattach to running session

---

## From Your iPhone

1. SSH into your PC: `ssh pepel@100.67.100.111`
2. Enter WSL: `wsl`
3. Start Claude: `~/claude-session.sh`
4. Work with Claude...
5. Detach when done: `Ctrl+B`, then `D`
6. Close Termius - session keeps running!
7. Later: reconnect, `wsl`, `tmux attach -t claude`
