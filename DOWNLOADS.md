# Required Downloads

## On Your Windows PC

| Software | Link | Purpose |
|----------|------|---------|
| **Tailscale** | https://tailscale.com/download/windows | Secure networking between devices |

OpenSSH Server is built into Windows - no download needed.

## On Your iPhone

| App | App Store Link | Purpose |
|-----|----------------|---------|
| **Tailscale** | Search "Tailscale" in App Store | Secure networking |
| **Termius** | Search "Termius" in App Store | SSH terminal client |

## Quick Start Order

1. Download & install **Tailscale on Windows**
2. Sign in to Tailscale (Google/Microsoft/GitHub)
3. Run `setup-ssh-server.ps1` as Administrator
4. Run `check-status.ps1` to get your Tailscale IP
5. Install **Tailscale on iPhone** → sign in with same account
6. Install **Termius on iPhone**
7. In Termius: create connection to your Tailscale IP, port 22
8. Connect and run `claude`!
