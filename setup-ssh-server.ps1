# SSH Server Setup Script for Windows
# Run this script as Administrator

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  SSH Server Setup for Claude Terminal" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if running as admin
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "ERROR: Please run this script as Administrator!" -ForegroundColor Red
    Write-Host "Right-click PowerShell -> Run as Administrator" -ForegroundColor Yellow
    exit 1
}

# Step 1: Install OpenSSH Server
Write-Host "[1/5] Checking OpenSSH Server installation..." -ForegroundColor Yellow
$sshCapability = Get-WindowsCapability -Online | Where-Object Name -like 'OpenSSH.Server*'

if ($sshCapability.State -eq "Installed") {
    Write-Host "      OpenSSH Server is already installed." -ForegroundColor Green
} else {
    Write-Host "      Installing OpenSSH Server..." -ForegroundColor Yellow
    Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
    Write-Host "      OpenSSH Server installed!" -ForegroundColor Green
}

# Step 2: Start SSH Service
Write-Host "[2/5] Starting SSH service..." -ForegroundColor Yellow
Start-Service sshd -ErrorAction SilentlyContinue
$service = Get-Service sshd
if ($service.Status -eq "Running") {
    Write-Host "      SSH service is running." -ForegroundColor Green
} else {
    Write-Host "      ERROR: Failed to start SSH service." -ForegroundColor Red
    exit 1
}

# Step 3: Set service to auto-start
Write-Host "[3/5] Configuring SSH to start automatically..." -ForegroundColor Yellow
Set-Service -Name sshd -StartupType 'Automatic'
Write-Host "      SSH service set to automatic startup." -ForegroundColor Green

# Step 4: Configure Firewall
Write-Host "[4/5] Configuring firewall..." -ForegroundColor Yellow
$firewallRule = Get-NetFirewallRule -Name "OpenSSH-Server-In-TCP" -ErrorAction SilentlyContinue
if ($firewallRule) {
    Write-Host "      Firewall rule already exists." -ForegroundColor Green
} else {
    New-NetFirewallRule -Name "OpenSSH-Server-In-TCP" -DisplayName "OpenSSH Server (sshd)" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22 | Out-Null
    Write-Host "      Firewall rule created." -ForegroundColor Green
}

# Step 5: Create .ssh directory if needed
Write-Host "[5/5] Setting up SSH directory..." -ForegroundColor Yellow
$sshDir = "$env:USERPROFILE\.ssh"
if (-not (Test-Path $sshDir)) {
    New-Item -ItemType Directory -Path $sshDir | Out-Null
    Write-Host "      Created $sshDir" -ForegroundColor Green
} else {
    Write-Host "      SSH directory already exists." -ForegroundColor Green
}

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Your connection details:" -ForegroundColor Yellow
Write-Host "  Username: $env:USERNAME" -ForegroundColor White
Write-Host "  Local IP: $((Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.InterfaceAlias -notlike '*Loopback*' -and $_.IPAddress -notlike '169.*'} | Select-Object -First 1).IPAddress)" -ForegroundColor White
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Install Tailscale: https://tailscale.com/download/windows" -ForegroundColor White
Write-Host "  2. Run 'tailscale ip -4' to get your Tailscale IP" -ForegroundColor White
Write-Host "  3. Install Tailscale on iPhone and sign in with same account" -ForegroundColor White
Write-Host "  4. Install Termius on iPhone" -ForegroundColor White
Write-Host "  5. Connect to your Tailscale IP on port 22" -ForegroundColor White
Write-Host ""
