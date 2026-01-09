# Status Check Script
# Run this to verify your setup is working

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Connection Status Check" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check SSH Service
Write-Host "[SSH Service]" -ForegroundColor Yellow
$sshService = Get-Service sshd -ErrorAction SilentlyContinue
if ($sshService) {
    if ($sshService.Status -eq "Running") {
        Write-Host "  Status: RUNNING" -ForegroundColor Green
    } else {
        Write-Host "  Status: STOPPED" -ForegroundColor Red
        Write-Host "  Fix: Run 'Start-Service sshd' as Administrator" -ForegroundColor Yellow
    }
} else {
    Write-Host "  Status: NOT INSTALLED" -ForegroundColor Red
    Write-Host "  Fix: Run setup-ssh-server.ps1 as Administrator" -ForegroundColor Yellow
}
Write-Host ""

# Check Firewall Rule
Write-Host "[Firewall Rule]" -ForegroundColor Yellow
$fwRule = Get-NetFirewallRule -Name "*ssh*" -ErrorAction SilentlyContinue
if ($fwRule) {
    Write-Host "  Status: CONFIGURED" -ForegroundColor Green
} else {
    Write-Host "  Status: NOT FOUND" -ForegroundColor Red
}
Write-Host ""

# Check Tailscale
Write-Host "[Tailscale]" -ForegroundColor Yellow
$tailscale = Get-Command tailscale -ErrorAction SilentlyContinue
if ($tailscale) {
    try {
        $tsIP = & tailscale ip -4 2>$null
        if ($tsIP) {
            Write-Host "  Status: CONNECTED" -ForegroundColor Green
            Write-Host "  Your Tailscale IP: $tsIP" -ForegroundColor Cyan
        } else {
            Write-Host "  Status: NOT CONNECTED" -ForegroundColor Yellow
            Write-Host "  Fix: Open Tailscale and sign in" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "  Status: ERROR" -ForegroundColor Red
    }
} else {
    Write-Host "  Status: NOT INSTALLED" -ForegroundColor Red
    Write-Host "  Download: https://tailscale.com/download/windows" -ForegroundColor Yellow
}
Write-Host ""

# Check Claude Code
Write-Host "[Claude Code]" -ForegroundColor Yellow
$claude = Get-Command claude -ErrorAction SilentlyContinue
if ($claude) {
    Write-Host "  Status: INSTALLED" -ForegroundColor Green
    Write-Host "  Path: $($claude.Source)" -ForegroundColor Gray
} else {
    Write-Host "  Status: NOT FOUND IN PATH" -ForegroundColor Yellow
}
Write-Host ""

# Connection Info Summary
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Connection Details for iPhone" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Username: $env:USERNAME" -ForegroundColor White
Write-Host "  Port: 22" -ForegroundColor White

if ($tsIP) {
    Write-Host "  Host: $tsIP (use this in Termius)" -ForegroundColor Green
} else {
    Write-Host "  Host: Install/connect Tailscale first" -ForegroundColor Yellow
}
Write-Host ""
