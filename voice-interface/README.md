# Claude Voice Interface

Two-way voice communication with Claude Code from your iPhone.

## Quick Start

### 1. Install Node.js (if not already installed)

Download from: https://nodejs.org/ (LTS version recommended)

Or via winget:
```powershell
winget install OpenJS.NodeJS.LTS
```

### 2. Install Dependencies

```powershell
cd "C:\Users\pepel\Iphone-ClaudeTerminal-Project\voice-interface"
npm install
```

### 3. Start the Server

```powershell
npm start
```

You'll see:
```
╔════════════════════════════════════════════════════════╗
║         Claude Voice Interface Server                  ║
╠════════════════════════════════════════════════════════╣
║  Local:     http://localhost:3000                      ║
║  Network:   http://<your-tailscale-ip>:3000            ║
╠════════════════════════════════════════════════════════╣
║  Open this URL on your iPhone to start talking!        ║
╚════════════════════════════════════════════════════════╝
```

### 4. Open on iPhone

1. Open Safari on your iPhone
2. Go to: `http://100.67.100.111:3000` (your Tailscale IP)
3. Tap "Start Session"
4. Tap the microphone button and speak!

## Features

- **Voice Input**: Tap mic button, speak your message
- **Voice Output**: Claude's responses are read aloud (toggle-able)
- **Text Input**: Type messages if you prefer
- **Continuous Mode**: Auto-listens after each response
- **Real-time**: Streaming responses via WebSocket

## Controls

| Control | Function |
|---------|----------|
| Start Session | Connect to Claude Code |
| End Session | Disconnect |
| Microphone | Hold to speak (tap to toggle) |
| Auto-speak | Toggle voice output on/off |
| Continuous | Auto-listen after each response |

## Troubleshooting

### "Speech recognition not supported"
- Use Safari on iPhone (Chrome iOS doesn't support it)
- Make sure you're using HTTPS or localhost

### "Microphone access denied"
- Go to Settings → Safari → Microphone
- Allow access for this site

### "Connection error"
- Make sure the server is running
- Check Tailscale is connected on both devices
- Try refreshing the page

### "Claude is not running"
- Click "Start Session" first
- Check that Claude Code is installed on the PC

## Firewall

If you can't connect from your phone, allow port 3000:

```powershell
# Run as Administrator
New-NetFirewallRule -Name "ClaudeVoice" -DisplayName "Claude Voice Interface" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 3000
```

## Add to Home Screen

For app-like experience on iPhone:
1. Open the page in Safari
2. Tap Share button
3. Tap "Add to Home Screen"
4. Name it "Claude Voice"

Now you have a home screen icon that opens full-screen!
