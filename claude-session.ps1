# Claude Session Manager for Windows
# This script manages Claude Code sessions with persistence

param(
    [Parameter(Position=0)]
    [string]$Action = "help"
)

$SessionName = "claude-session"

function Show-Help {
    Write-Host ""
    Write-Host "Claude Session Manager" -ForegroundColor Cyan
    Write-Host "=====================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Commands:" -ForegroundColor Yellow
    Write-Host "  .\claude-session.ps1 start    - Start a new Claude session"
    Write-Host "  .\claude-session.ps1 resume   - Resume existing session (or start new)"
    Write-Host "  .\claude-session.ps1 stop     - Stop the current session"
    Write-Host "  .\claude-session.ps1 status   - Check if a session is running"
    Write-Host ""
}

function Start-ClaudeSession {
    Write-Host "Starting new Claude session..." -ForegroundColor Green
    # Start Claude directly (Windows doesn't have tmux natively)
    # For persistence, we'll use a different approach
    claude
}

function Get-SessionStatus {
    $claudeProcess = Get-Process -Name "claude" -ErrorAction SilentlyContinue
    if ($claudeProcess) {
        Write-Host "Claude session is RUNNING (PID: $($claudeProcess.Id))" -ForegroundColor Green
    } else {
        Write-Host "No Claude session running" -ForegroundColor Yellow
    }
}

switch ($Action.ToLower()) {
    "start" { Start-ClaudeSession }
    "resume" { Start-ClaudeSession }
    "status" { Get-SessionStatus }
    "stop" {
        Stop-Process -Name "claude" -ErrorAction SilentlyContinue
        Write-Host "Session stopped" -ForegroundColor Yellow
    }
    default { Show-Help }
}
