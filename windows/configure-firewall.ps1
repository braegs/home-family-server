#Requires -RunAsAdministrator
<#
.SYNOPSIS
  LAN-only Windows Defender Firewall rules for a home family server.

.DESCRIPTION
  Allows SMB file sharing (TCP 445) and Immich (TCP 2283) only from your home
  network, and blocks those ports from everywhere else. Never forward these
  ports on your router.

.PARAMETER LanSubnet
  Your home network in CIDR form. Default: 192.168.1.0/24

.EXAMPLE
  .\configure-firewall.ps1
  .\configure-firewall.ps1 -LanSubnet 192.168.0.0/24
#>
param(
  [string]$LanSubnet = "192.168.1.0/24"
)

$ErrorActionPreference = "Stop"

if ($LanSubnet -notmatch '^(\d{1,3}\.){3}\d{1,3}/\d{1,2}$') {
  throw "LanSubnet must look like 192.168.1.0/24 (got: $LanSubnet)"
}

$rules = @(
  @{ Name = "HomeFamilyServer-SMB-LAN";    Display = "Home Family Server - SMB (TCP 445) LAN only";     Port = 445  },
  @{ Name = "HomeFamilyServer-Immich-LAN"; Display = "Home Family Server - Immich (TCP 2283) LAN only"; Port = 2283 }
)

foreach ($r in $rules) {
  $blockName = "$($r.Name)-BlockOthers"

  # Remove previous versions of our rules so re-running is safe.
  Get-NetFirewallRule -Name $r.Name -ErrorAction SilentlyContinue | Remove-NetFirewallRule
  Get-NetFirewallRule -Name $blockName -ErrorAction SilentlyContinue | Remove-NetFirewallRule

  # Allow only from the home network.
  $allow = @{
    Name = $r.Name; DisplayName = $r.Display; Direction = "Inbound"; Action = "Allow"
    Protocol = "TCP"; LocalPort = $r.Port; RemoteAddress = $LanSubnet; Profile = "Any"
  }
  New-NetFirewallRule @allow | Out-Null

  # Explicitly block the same port from any other address. Block rules win over
  # Allow rules, so built-in "File and Printer Sharing" allow rules cannot open
  # SMB to other networks (for example when a laptop joins public Wi-Fi).
  $block = @{
    Name = $blockName; DisplayName = "$($r.Display) - block others"; Direction = "Inbound"; Action = "Block"
    Protocol = "TCP"; LocalPort = $r.Port; RemoteAddress = "Any"; Profile = "Any"
  }
  New-NetFirewallRule @block | Out-Null
}

Write-Host ""
Write-Host "Firewall rules installed. SMB (445) and Immich (2283) are allowed only from $LanSubnet." -ForegroundColor Green
Get-NetFirewallRule -Name "HomeFamilyServer-*" |
  Select-Object Name, DisplayName, Action, Enabled, Profile |
  Format-Table -AutoSize
