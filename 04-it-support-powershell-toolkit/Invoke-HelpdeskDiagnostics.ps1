<#
.SYNOPSIS
    1st-Level Windows & Network Helpdesk Diagnostic Collector
.DESCRIPTION
    Non-destructive workstation triage script for 1st/2nd-level IT Support.
    Gathers OS version, uptime, disk health, IP/gateway/DNS config, and optional TCP/DNS reachability,
    then formats a clean summary ready to paste into Jira Service Management or ServiceNow tickets.
.EXAMPLE
    .\Invoke-HelpdeskDiagnostics.ps1
    .\Invoke-HelpdeskDiagnostics.ps1 -TargetHost "github.com" -Port 443
    .\Invoke-HelpdeskDiagnostics.ps1 -SkipNetwork -AsJson
#>

param (
    [string]$TargetHost = "github.com",
    [int]$Port = 443,
    [switch]$SkipNetwork,
    [switch]$AsJson
)

$ErrorActionPreference = "SilentlyContinue"

# 1. System & OS details
$os = Get-CimInstance -ClassName Win32_OperatingSystem
$uptimeSpan = if ($os.LastBootUpTime) { (Get-Date) - $os.LastBootUpTime } else { [TimeSpan]::Zero }
$uptimeFormatted = "{0}d {1}h {2}m" -f $uptimeSpan.Days, $uptimeSpan.Hours, $uptimeSpan.Minutes

# 2. Primary Disk (C:) space health
$disk = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID='C:'"
$diskFreeGB = if ($disk.FreeSpace) { [math]::Round($disk.FreeSpace / 1GB, 2) } else { 0 }
$diskTotalGB = if ($disk.Size) { [math]::Round($disk.Size / 1GB, 2) } else { 0 }
$diskFreePct = if ($disk.Size -gt 0) { [math]::Round(($disk.FreeSpace / $disk.Size) * 100, 1) } else { 0 }
$diskStatus = if ($diskFreePct -lt 10) { "CRITICAL (<10% free)" } elseif ($diskFreePct -lt 20) { "WARNING (<20% free)" } else { "HEALTHY" }

# 3. Active IPv4 adapter & DNS configuration
$netConfig = Get-NetIPConfiguration | Where-Object { $null -ne $_.IPv4DefaultGateway } | Select-Object -First 1
$ipv4 = if ($netConfig) { ($netConfig.IPv4Address | Select-Object -First 1).IPAddress } else { "Unavailable" }
$gateway = if ($netConfig) { ($netConfig.IPv4DefaultGateway | Select-Object -First 1).NextHop } else { "Unavailable" }
$dnsServers = if ($netConfig) { ($netConfig.DNSServer | Where-Object { $_.AddressFamily -eq 2 }).ServerAddresses -join ", " } else { "Unavailable" }

# 4. Optional DNS & TCP reachability probe
$dnsStatus = "Skipped"
$tcpStatus = "Skipped"
if (-not $SkipNetwork) {
    $dnsResult = Resolve-DnsName -Name $TargetHost -Type A -ErrorAction SilentlyContinue | Select-Object -First 1
    $dnsStatus = if ($dnsResult) { "OK ($($dnsResult.IPAddress))" } else { "FAILED" }

    $tcpResult = Test-NetConnection -ComputerName $TargetHost -Port $Port -WarningAction SilentlyContinue
    $tcpStatus = if ($tcpResult -and $tcpResult.TcpTestSucceeded) { "OK (Port $Port open)" } else { "FAILED (Port $Port unreachable)" }
}

$report = [PSCustomObject]@{
    TimestampUtc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    Hostname     = $env:COMPUTERNAME
    OS           = if ($os) { "$($os.Caption) (Build $($os.BuildNumber))" } else { "Unknown" }
    Uptime       = $uptimeFormatted
    DiskC        = "$diskFreeGB GB / $diskTotalGB GB free ($diskFreePct% - $diskStatus)"
    IPv4         = $ipv4
    Gateway      = $gateway
    DnsServers   = if ($dnsServers) { $dnsServers } else { "None detected" }
    DnsProbe     = "$TargetHost -> $dnsStatus"
    TcpProbe     = "${TargetHost}:${Port} -> $tcpStatus"
}

if ($AsJson) {
    $report | ConvertTo-Json -Depth 3
} else {
    Write-Host "`n================ HELPDESK TICKET DIAGNOSTICS ================" -ForegroundColor Cyan
    $report.PSObject.Properties | ForEach-Object {
        Write-Host ("{0,-14}: {1}" -f $_.Name, $_.Value)
    }
    Write-Host "=============================================================`n" -ForegroundColor Cyan
}
