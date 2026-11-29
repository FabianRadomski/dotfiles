# vpn-toggle.ps1 - left-click action for the YASB VPN widget (Windows built-in VPN client).
# Connected -> disconnect. Disconnected -> dial the profile with rasdial (saved credentials);
# if that fails (no saved creds, MFA/EAP prompt...) open the Windows connect dialog instead.
# Optional: set YASB_VPN_PROFILE in %USERPROFILE%\.config\yasb\.env or the user environment
# to pick a specific profile; otherwise the first VPN profile found is used.

$ErrorActionPreference = 'SilentlyContinue'
$Pending = Join-Path $env:TEMP 'yasb-vpn-pending'

# Currently connected built-in VPN? (PPP adapter name == profile name)
$up = [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() |
    Where-Object { $_.OperationalStatus -eq 'Up' -and $_.NetworkInterfaceType -eq 'Ppp' } |
    Select-Object -First 1

if ($up) {
    Remove-Item $Pending -Force
    & rasdial.exe "$($up.Name)" /disconnect | Out-Null
    exit
}

$name = $env:YASB_VPN_PROFILE
if (-not $name) {
    $p = @(Get-VpnConnection) + @(Get-VpnConnection -AllUserConnection) |
        Where-Object { $_ } | Select-Object -First 1
    $name = $p.Name
}
if (-not $name) {
    Start-Process 'ms-settings:network-vpn'   # no profile at all - let the user set one up
    exit
}

Set-Content -Path $Pending -Value (Get-Date -Format o)   # widget shows amber "connecting"
& rasdial.exe "$name" | Out-Null
if ($LASTEXITCODE -ne 0) {
    & rasphone.exe -d "$name"
}
