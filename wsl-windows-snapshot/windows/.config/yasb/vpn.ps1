# vpn.ps1 - VPN status for YASB's custom widget (always visible).
# Prints ONE line of Qt rich text; the bar's QLabel renders it with inline colours:
#   connected   -> green VPN glyph + connection name
#   connecting  -> amber glyph (vpn-toggle.ps1 just started a dial, < 60 s ago)
#   off         -> dimmed glyph only
# Detection is a single .NET call (no module loading per poll, same on PS 5.1 and 7).
# Never set exec_options.encoding in config.yaml for this widget - UTF-8 is forced here.

$ErrorActionPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

$ColorOn         = '#6ccf7f'
$ColorConnecting = '#e8b45a'
$ColorOff        = 'rgb(134,134,134)'   # --yasb-fg-muted
$Glyph           = [string][char]0xE705 # Segoe Fluent "VPN"
$Pending         = Join-Path $env:TEMP 'yasb-vpn-pending'

function Get-ActiveVpnName {
    $nics = [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() |
        Where-Object { $_.OperationalStatus -eq 'Up' }
    $junk = 'isatap|teredo|6to4|loopback|pseudo-interface|bluetooth'
    # 1. known third-party client adapters
    $known = 'PANGP|GlobalProtect|AnyConnect|Cisco Secure Client|FortiClient|Fortinet|WireGuard|OpenVPN|TAP-Windows|Ivanti|Pulse Secure|Check Point|SonicWall|Juniper|Sophos'
    $hit = $nics | Where-Object { $_.Description -match $known -or $_.Name -match $known } | Select-Object -First 1
    if ($hit) { return $hit.Name }
    # 2. built-in Windows client: a PPP/tunnel adapter whose Name is the VPN profile name
    $hit = $nics | Where-Object {
        ($_.NetworkInterfaceType -eq 'Ppp' -or $_.NetworkInterfaceType -eq 'Tunnel') -and
        ($_.Name + ' ' + $_.Description) -notmatch $junk
    } | Select-Object -First 1
    if ($hit) { return $hit.Name }
    # 3. catch-all
    $hit = $nics | Where-Object { $_.Name -match '\bvpn\b' } | Select-Object -First 1
    if ($hit) { return 'VPN' }
    return $null
}

function Out-Glyph([string]$color, [string]$text) {
    $icon = "<span style=""font-family:'Segoe Fluent Icons','Segoe MDL2 Assets'; font-size:15px; color:$color"">$Glyph</span>"
    if ($text) { $icon += '&nbsp;' + [System.Net.WebUtility]::HtmlEncode($text) }
    Write-Output $icon
}

$name = Get-ActiveVpnName
if ($name) {
    Remove-Item $Pending -Force
    $name = $name.Trim()
    if ($name.Length -gt 24) { $name = $name.Substring(0, 23) + [char]0x2026 }
    Out-Glyph $ColorOn $name
}
elseif ((Test-Path $Pending) -and ((Get-Date) - (Get-Item $Pending).LastWriteTime).TotalSeconds -lt 60) {
    Out-Glyph $ColorConnecting ''
}
else {
    Out-Glyph $ColorOff ''
}
