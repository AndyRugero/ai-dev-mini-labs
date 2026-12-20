<#
.SYNOPSIS
    Interactive IT Support & Active Directory Terminal Cheat Sheet
.DESCRIPTION
    Run this script anytime in PowerShell to quickly look up Active Directory concepts,
    German/English helpdesk vocabulary, Windows/network diagnostic commands, or enterprise GPO rules.
.EXAMPLE
    .\Get-ITSupportCheatSheet.ps1 -Section Commands
    .\Get-ITSupportCheatSheet.ps1 -Section Vocab
    .\Get-ITSupportCheatSheet.ps1 -Section All
#>

param (
    [ValidateSet("All", "AD", "Vocab", "Commands", "Policies")]
    [string]$Section = "All"
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

function Show-Header {
    param([string]$Title)
    Write-Host "`n========================================================" -ForegroundColor Cyan
    Write-Host "  $Title" -ForegroundColor Cyan
    Write-Host "========================================================" -ForegroundColor Cyan
}

if ($Section -eq "All" -or $Section -eq "AD") {
    Show-Header "1. ACTIVE DIRECTORY HIERARCHY & GROUPS"
    Write-Host "Hierarchy : Forest -> Domain -> OUs -> Objects" -ForegroundColor Yellow
    Write-Host "Forest    : Top-level security boundary (corp.global)" -ForegroundColor Gray
    Write-Host "Domain    : Logical boundary of users & policies (corp.local)" -ForegroundColor Gray
    Write-Host "OU        : Container for organizing objects AND applying GPOs" -ForegroundColor Green
    Write-Host "SecGroup  : Grants folder/VPN/app permissions (NOT for GPOs)" -ForegroundColor Green
    Write-Host "DistGroup : Email distribution lists ONLY" -ForegroundColor Gray
    Write-Host "AGDLP     : Account -> Global Group -> Domain Local Group -> Permission" -ForegroundColor Magenta
}

if ($Section -eq "All" -or $Section -eq "Vocab") {
    Show-Header "2. GERMAN / ENGLISH IT HELPDESK VOCABULARY"
    $vocab = @(
        [PSCustomObject]@{ German = "Die Stoerung"; English = "Incident / Outage"; Example = "Kritische Stoerung im System" }
        [PSCustomObject]@{ German = "Das Benutzerkonto"; English = "User Account"; Example = "Benutzerkonto ist gesperrt" }
        [PSCustomObject]@{ German = "Die Zugriffsberechtigung"; English = "Access Permission"; Example = "Zugriff auf Netzlaufwerk Support" }
        [PSCustomObject]@{ German = "Kennwort zuruecksetzen"; English = "Reset Password"; Example = "Kennwort zuruecksetzen erforderlich" }
        [PSCustomObject]@{ German = "Die Fehlerbehebung"; English = "Troubleshooting"; Example = "Strukturierte Netzwerk-Fehlerbehebung" }
    )
    $vocab | Format-Table -AutoSize
}

if ($Section -eq "All" -or $Section -eq "Commands") {
    Show-Header "3. CLI DIAGNOSTIC COMMANDS CHEAT SHEET"
    Write-Host "ipconfig /all       : View IP, Subnet, Gateway, DNS" -ForegroundColor White
    Write-Host "ipconfig /flushdns  : Clear DNS resolver cache" -ForegroundColor White
    Write-Host "nslookup <host>     : Test DNS resolution" -ForegroundColor White
    Write-Host "ping -t <ip>        : Continuous connectivity test" -ForegroundColor White
    Write-Host "tracert <ip>        : Trace network route & latency hops" -ForegroundColor White
    Write-Host "sfc /scannow        : Repair corrupted Windows system files" -ForegroundColor Yellow
    Write-Host "DISM /Online ...    : Repair Windows Component Store" -ForegroundColor Yellow
    Write-Host "gpupdate /force     : Instantly re-apply Group Policies (GPO)" -ForegroundColor Cyan
    Write-Host "gpresult /r         : Display applied GPOs for user/computer" -ForegroundColor Cyan
    Write-Host "eventvwr.msc        : Open Event Viewer (Event ID 4740 = Lockout)" -ForegroundColor Cyan
}

if ($Section -eq "All" -or $Section -eq "Policies") {
    Show-Header "4. ENTERPRISE GPO PASSWORD & INCIDENT POLICIES"
    Write-Host "Password Length    : 12+ characters minimum" -ForegroundColor Gray
    Write-Host "Password History   : 24 passwords remembered" -ForegroundColor Gray
    Write-Host "Lockout Threshold  : 5 failed attempts = Account Locked" -ForegroundColor Red
    Write-Host "Lockout Duration   : 30 minutes (or manual IT unlock)" -ForegroundColor Red
    Write-Host "Audit Event ID     : 4740 (Account Lockout - check Caller Computer Name)" -ForegroundColor Yellow
    Write-Host "Sev-1 / P1         : Highest priority incident (Business-critical outage)" -ForegroundColor Red
}
