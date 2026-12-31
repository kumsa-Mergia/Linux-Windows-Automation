
# ============================================================
# Windows Network Discovery and Remote Desktop Configuration
# ============================================================
# Run PowerShell as Administrator
# ============================================================

Write-Host "==============================================" -ForegroundColor Cyan
Write-Host " Windows Network & RDP Configuration" -ForegroundColor Cyan
Write-Host "==============================================" -ForegroundColor Cyan

# 1. Check Administrator Privileges
$isAdmin = ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()
).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "[ERROR] Please run PowerShell as Administrator." -ForegroundColor Red
    exit 1
}

Write-Host "[SUCCESS] Administrator privileges confirmed." -ForegroundColor Green


# 2. Enable Network Discovery
Write-Host "`n[INFO] Enabling Network Discovery..." -ForegroundColor Yellow

try {
    Set-NetFirewallRule -DisplayGroup "Network Discovery" `
        -Enabled True -ErrorAction Stop

    Write-Host "[SUCCESS] Network Discovery enabled." -ForegroundColor Green
}
catch {
    Write-Host "[WARNING] Could not enable Network Discovery: $_" -ForegroundColor Yellow
}


# 3. Allow ICMPv4 Echo Requests (Ping)
Write-Host "`n[INFO] Configuring ICMPv4 Ping..." -ForegroundColor Yellow

try {
    $icmpRule = Get-NetFirewallRule `
        -DisplayName "Allow ICMPv4 Ping" `
        -ErrorAction SilentlyContinue

    if (-not $icmpRule) {
        New-NetFirewallRule `
            -DisplayName "Allow ICMPv4 Ping" `
            -Description "Allow inbound IPv4 ICMP echo requests" `
            -Protocol ICMPv4 `
            -IcmpType 8 `
            -Direction Inbound `
            -Action Allow `
            -Profile Domain,Private `
            -ErrorAction Stop | Out-Null
    }
    else {
        $icmpRule | Set-NetFirewallRule `
            -Enabled True `
            -Action Allow `
            -Profile Domain,Private
    }

    Write-Host "[SUCCESS] ICMPv4 Ping rule configured." -ForegroundColor Green
}
catch {
    Write-Host "[WARNING] ICMP configuration failed: $_" -ForegroundColor Yellow
}


# 4. Enable Remote Desktop Firewall Rules
Write-Host "`n[INFO] Enabling Remote Desktop firewall rules..." -ForegroundColor Yellow

try {
    Enable-NetFirewallRule -DisplayGroup "Remote Desktop" `
        -ErrorAction Stop

    Write-Host "[SUCCESS] Remote Desktop firewall rules enabled." -ForegroundColor Green
}
catch {
    Write-Host "[WARNING] Could not enable RDP firewall rules: $_" -ForegroundColor Yellow
}


# 5. Enable Remote Desktop in Windows Registry
Write-Host "`n[INFO] Enabling Remote Desktop..." -ForegroundColor Yellow

try {
    Set-ItemProperty `
        -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" `
        -Name "fDenyTSConnections" `
        -Value 0 `
        -ErrorAction Stop

    Write-Host "[SUCCESS] Remote Desktop enabled in registry." -ForegroundColor Green
}
catch {
    Write-Host "[ERROR] Failed to enable Remote Desktop: $_" -ForegroundColor Red
}


# 6. Configure Windows Firewall Outbound Traffic
Write-Host "`n[INFO] Configuring outbound firewall traffic..." -ForegroundColor Yellow

try {
    Set-NetFirewallProfile `
        -Profile Domain,Private,Public `
        -DefaultOutboundAction Allow `
        -ErrorAction Stop

    Write-Host "[SUCCESS] Default outbound traffic allowed." -ForegroundColor Green
}
catch {
    Write-Host "[WARNING] Firewall profile configuration failed: $_" -ForegroundColor Yellow
}


# 7. Display Network Connection Profiles
Write-Host "`n[INFO] Current Network Connection Profiles:" -ForegroundColor Cyan

Get-NetConnectionProfile |
    Format-Table InterfaceIndex, InterfaceAlias, NetworkCategory, IPv4Connectivity -AutoSize


# 8. Check Remote Desktop Listening Port
Write-Host "`n[INFO] Checking Remote Desktop Port 3389..." -ForegroundColor Yellow

$rdpListener = Get-NetTCPConnection `
    -LocalPort 3389 `
    -State Listen `
    -ErrorAction SilentlyContinue

if ($rdpListener) {
    Write-Host "[SUCCESS] Remote Desktop is listening on port 3389." -ForegroundColor Green
    $rdpListener | Format-Table LocalAddress, LocalPort, State
}
else {
    Write-Host "[WARNING] RDP is not currently listening on port 3389." -ForegroundColor Yellow
    Write-Host "Check the Remote Desktop service and Windows configuration."
}


# 9. Check Remote Desktop Service
Write-Host "`n[INFO] Checking Remote Desktop Service..." -ForegroundColor Yellow

Get-Service -Name TermService |
    Format-Table Name, Status, StartType -AutoSize


# 10. Display Firewall Profiles
Write-Host "`n[INFO] Windows Firewall Profile Status:" -ForegroundColor Cyan

Get-NetFirewallProfile |
    Format-Table Name, Enabled, DefaultInboundAction, DefaultOutboundAction -AutoSize


# 11. Final Summary
Write-Host "`n==============================================" -ForegroundColor Cyan
Write-Host " Configuration Process Completed" -ForegroundColor Green
Write-Host "==============================================" -ForegroundColor Cyan

Write-Host "Network Discovery : Configured"
Write-Host "ICMPv4 Ping       : Configured"
Write-Host "Remote Desktop    : Enabled"
Write-Host "Firewall Outbound : Allow"
Write-Host "RDP Port          : 3389"

Write-Host "`nNOTE: Verify the RDP listener and firewall settings before connecting." -ForegroundColor Yellow

