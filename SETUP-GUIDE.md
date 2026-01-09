# iPhone to Claude Terminal - SSH Setup Guide

This guide walks you through connecting your iPhone to your Windows PC terminal so you can use Claude Code remotely with full interactive control (including approving tools).

---

## Overview

```
iPhone (Termius App) → Tailscale VPN → Your Windows PC → Claude Code
```

---

## Step 1: Enable OpenSSH Server on Windows

OpenSSH is built into Windows 10/11, you just need to enable it.

### Option A: Via Settings (Easiest)

1. Open **Settings** → **Apps** → **Optional Features**
2. Click **Add a feature**
3. Search for **"OpenSSH Server"**
4. Click **Install**
5. Wait for installation to complete

### Option B: Via PowerShell (Run as Administrator)

```powershell
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
```

---

## Step 2: Start and Configure SSH Service

Open **PowerShell as Administrator** and run:

```powershell
# Start the SSH service
Start-Service sshd

# Set it to start automatically on boot
Set-Service -Name sshd -StartupType 'Automatic'

# Verify it's running
Get-Service sshd
```

You should see `Status: Running`.

---

## Step 3: Configure Windows Firewall

The OpenSSH installer usually creates this rule automatically, but verify it exists:

```powershell
# Check if firewall rule exists
Get-NetFirewallRule -Name *ssh*

# If no rule exists, create one:
New-NetFirewallRule -Name sshd -DisplayName 'OpenSSH Server (sshd)' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22
```

---

## Step 4: Install Tailscale (Secure Networking)

Tailscale creates a secure private network between your devices - no port forwarding needed.

### On Windows PC:

1. Go to: https://tailscale.com/download/windows
2. Download and install
3. Sign in (Google, Microsoft, or GitHub account)
4. Your PC will get an IP like `100.x.x.x` - note this down!

### On iPhone:

1. Open App Store
2. Search for **"Tailscale"**
3. Install and sign in with the **same account**
4. Your iPhone joins the same network

### Verify Connection:

On your PC, run:
```powershell
tailscale status
```

You should see both your PC and iPhone listed.

---

## Step 5: Install Terminal App on iPhone

Recommended apps (in order of preference):

### Termius (Recommended - Free)
- Download from App Store
- Clean interface, good keyboard
- Free tier is sufficient

### Blink Shell ($20, but excellent)
- Best terminal experience on iOS
- Supports mosh for unstable connections

### a-Shell (Free)
- Lightweight option

---

## Step 6: Configure iPhone SSH Connection

In Termius (or your chosen app):

1. Tap **+** to add new host
2. Configure:
   - **Alias:** Home PC
   - **Hostname:** Your Tailscale IP (e.g., `100.100.100.100`)
   - **Port:** 22
   - **Username:** Your Windows username (run `whoami` in PowerShell to confirm)
   - **Password:** Your Windows password

3. Save and tap to connect
4. Accept the host key fingerprint on first connection

---

## Step 7: Set Up SSH Keys (Optional but Recommended)

Using SSH keys is more secure and convenient than passwords.

### Generate key on iPhone (in Termius):
1. Go to **Keychain** → **Keys**
2. Tap **+** → **Generate Key**
3. Keep defaults (ED25519), tap **Generate**
4. Export the **public key** (share → copy)

### Add public key to Windows:

1. On your PC, create/edit this file:
   ```
   C:\Users\pepel\.ssh\authorized_keys
   ```

2. Paste your public key (one line)

3. Set correct permissions (PowerShell as Admin):
   ```powershell
   icacls "C:\Users\pepel\.ssh\authorized_keys" /inheritance:r /grant:r "pepel:F" /grant:r "SYSTEM:F"
   ```

---

## Step 8: Test the Connection

1. Open Termius on iPhone
2. Connect to your saved host
3. You should see a Windows command prompt
4. Run: `claude --version` to verify Claude Code works

---

## Step 9: Keep Sessions Alive with Windows Terminal + tmux

If your connection drops, you'll lose your Claude session. Solution: use a terminal multiplexer.

### Install Windows Subsystem for Linux (WSL):

```powershell
wsl --install
```

Then in WSL, you can use `tmux`:

```bash
# Start a new tmux session
tmux new -s claude

# Run claude inside tmux
claude

# Detach: Ctrl+B, then D
# Reattach later: tmux attach -t claude
```

Even if your iPhone disconnects, the session persists.

---

## Quick Reference

| What | Command/Location |
|------|------------------|
| Your Tailscale IP | Run `tailscale ip -4` |
| Windows Username | Run `whoami` |
| Start SSH Service | `Start-Service sshd` (Admin PowerShell) |
| SSH from iPhone | Connect in Termius to `<tailscale-ip>:22` |
| Run Claude | Just type `claude` after connecting |

---

## Troubleshooting

### "Connection refused"
- Is sshd service running? `Get-Service sshd`
- Is firewall allowing port 22? Check firewall rules

### "Permission denied"
- Double-check username/password
- Windows username is case-sensitive

### "Network unreachable"
- Is Tailscale running on both devices?
- Are both signed into the same Tailscale account?

### Slow/laggy connection
- This is normal over mobile data
- Consider Blink Shell with mosh for better experience

---

## Security Notes

- Tailscale traffic is encrypted end-to-end
- Your SSH port is NOT exposed to the public internet
- Only devices on your Tailscale network can connect
- Use SSH keys instead of passwords for better security
