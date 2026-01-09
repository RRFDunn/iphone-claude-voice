# Raspberry Pi as Always-On Relay

## The Problem It Solves

Your PC might:
- Go to sleep
- Be turned off
- Need updates/restarts

A Raspberry Pi can be always-on (uses ~3-5W, costs ~$5/year in electricity) and act as your reliable entry point.

---

## Cost Breakdown

### Minimum Setup (~$60-80)

| Item | Cost |
|------|------|
| Raspberry Pi Zero 2 W | $15 |
| Power supply | $10 |
| MicroSD card (32GB) | $8 |
| Case | $5 |
| **Total** | **~$40** |

*Pi Zero 2 W is small but capable. Good for relay/notification duties.*

### Recommended Setup (~$100-130)

| Item | Cost |
|------|------|
| Raspberry Pi 4 (4GB) | $55 |
| Official power supply | $15 |
| MicroSD card (64GB) | $12 |
| Case with fan | $15 |
| Ethernet cable (optional) | $5 |
| **Total** | **~$100** |

*Pi 4 can run Claude Code directly for simple tasks.*

### Premium Setup (~$140-180)

| Item | Cost |
|------|------|
| Raspberry Pi 5 (8GB) | $80 |
| Official power supply | $15 |
| NVMe SSD + adapter | $40 |
| Active cooling case | $20 |
| **Total** | **~$155** |

*Pi 5 is significantly faster, SSD makes it very responsive.*

---

## What the Pi Can Do

### Core Functions for Your Setup

#### 1. Wake-on-LAN Gateway
- PC can sleep when not in use
- Pi wakes it when you want to connect
- Saves power, PC available on demand

```
iPhone → Pi → "Wake up PC" → PC wakes → iPhone connects to PC
```

#### 2. Always-Available SSH Jump Host
- Pi is always on, always reachable
- SSH to Pi, then SSH to PC
- If PC is off, you can still reach the Pi

#### 3. Notification Hub
- Run ntfy.sh server
- Telegram bot
- Push notifications to your phone
- "Claude finished the build" alerts

#### 4. mosh Server
- mosh runs natively on Linux
- Better mobile experience than Windows WSL
- More reliable connection point

#### 5. Session Host
- Run tmux sessions ON the Pi
- Claude Code runs on PC, but session managed by Pi
- Even more resilient

#### 6. Monitoring Dashboard
- Web interface showing PC status
- Current Claude sessions
- Recent activity logs

### Additional Capabilities (Bonus)

#### Network-wide Ad Blocking (Pi-hole)
- Block ads on ALL devices on your network
- Free, effective, low maintenance
- One of the most popular Pi uses

#### Home Automation (Home Assistant)
- Control smart home devices
- Automate lights, thermostat, etc.
- Integrate Claude commands with home control
- "Hey Claude, turn off the lights"

#### Personal Cloud Storage
- Attach external drive
- Access files from anywhere
- Sync between devices

#### VPN Server (WireGuard/PiVPN)
- Alternative to Tailscale
- Full control over your VPN
- Access home network from anywhere

#### Media Server (Plex/Jellyfin)
- Stream your media library
- Accessible from phone

#### Network Monitor (Uptime Kuma)
- Monitor if your services are up
- Alert if PC goes offline
- Track uptime statistics

#### Git Server (Gitea)
- Self-hosted GitHub alternative
- Private repositories
- Backup your code locally

#### Backup Server
- Automated backups from PC
- Versioned file storage
- Peace of mind

---

## Architecture with Pi

### Basic Setup
```
iPhone → Tailscale → Pi (always-on)
                      ↓
                     SSH to PC (when needed)
                      ↓
                     Wake-on-LAN PC (if sleeping)
```

### Advanced Setup
```
iPhone → Tailscale → Pi
                      ├── SSH relay to PC
                      ├── tmux session manager
                      ├── Notification hub
                      ├── Web dashboard
                      └── Telegram bot

                     PC
                      └── Claude Code (heavy lifting)
```

---

## Power Consumption Comparison

| Device | Watts | Monthly Cost* |
|--------|-------|---------------|
| PC (idle) | 50-100W | $5-10 |
| PC (sleeping) | 2-5W | $0.20-0.50 |
| PC (off, WoL ready) | 1-2W | $0.10-0.20 |
| Pi 4 (active) | 3-5W | $0.30-0.50 |
| Pi Zero 2 W | 1-2W | $0.10-0.20 |

*Assuming $0.12/kWh

**With Pi + Wake-on-LAN:** PC sleeps until needed, Pi handles lightweight tasks. Best of both worlds.

---

## Is It Worth It?

### Get a Pi if you want:
- PC to sleep when not in use
- Reliable always-on entry point
- Run additional services (Pi-hole, Home Assistant, etc.)
- Learning Linux/self-hosting
- Notification/monitoring hub

### Skip the Pi if:
- PC is always on anyway
- You only need basic Claude access
- Don't want to maintain another device
- Tailscale + direct SSH is working fine

---

## My Recommendation

If you're interested, start with a **Raspberry Pi 4 (4GB)** for ~$100 total. It's the sweet spot of capability vs cost. You can always start simple (just Wake-on-LAN + SSH relay) and add more features over time.

The Pi 5 is faster but pricier and runs hotter (needs better cooling). The Zero 2 W is cheaper but limited for running multiple services.
