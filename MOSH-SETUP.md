# mosh Setup (Mobile Shell)

mosh is a replacement for SSH that handles mobile connections much better.

## Why mosh over SSH?

| Feature | SSH | mosh |
|---------|-----|------|
| Survives IP changes | No | Yes |
| Survives sleep/wake | No | Yes |
| Handles high latency | Poorly | Great |
| Local echo (instant typing) | No | Yes |
| Packet loss tolerance | Poor | Excellent |

**Perfect for mobile** - when your phone switches from WiFi to cellular, SSH drops. mosh keeps going.

## Requirements

- **Blink Shell** on iPhone ($20, but worth it for mosh support)
- **WSL** on Windows (mosh server only runs on Linux/Unix)

## Setup

### 1. Install WSL (if not already done)

```powershell
# In PowerShell as Admin
wsl --install
```

### 2. Install mosh server in WSL

```bash
sudo apt update
sudo apt install mosh -y
```

### 3. Open mosh port in Windows Firewall

mosh uses UDP ports 60000-61000. In PowerShell as Admin:

```powershell
New-NetFirewallRule -Name "mosh" -DisplayName "mosh server" -Enabled True -Direction Inbound -Protocol UDP -Action Allow -LocalPort 60000-61000
```

### 4. Get Blink Shell on iPhone

- Download from App Store ($20)
- It's the only iOS app with proper mosh support
- Also has great SSH, so replaces Termius

### 5. Configure Blink Shell

1. Open Blink Shell
2. Type `config` to open settings
3. Add new host:
   - Host: `100.67.100.111`
   - User: `pepel`
   - Port: 22
   - Mosh: `mosh --server=/usr/bin/mosh-server`

### 6. Connect

In Blink Shell:
```
mosh pepel@100.67.100.111
```

Then type `wsl` to enter Linux environment.

---

## How mosh Works

1. Initial connection uses SSH (for authentication)
2. Then switches to UDP for the session
3. UDP handles packet loss and IP changes gracefully
4. Your keystrokes are echoed locally (feels instant)
5. Server and client sync state when connection resumes

---

## Combining mosh + tmux

This is the ultimate mobile setup:

1. **mosh** handles the unreliable mobile connection
2. **tmux** handles session persistence on the server

Even if mosh somehow disconnects, your tmux session is still running. Just mosh back in and `tmux attach`.

---

## Limitations

- mosh doesn't support scrollback (use tmux for that)
- Needs UDP ports open (may not work on some restrictive networks)
- One-time $20 cost for Blink Shell
