# Module 04 — IT Support PowerShell & Active Directory Toolkit

Practical 1st- and 2nd-level Service Desk utilities, Windows/network triage automation, and an Active Directory troubleshooting runbook built for bilingual (**DE / EN**) enterprise support teams.

## Files

| File | Purpose |
| :--- | :--- |
| [`Invoke-HelpdeskDiagnostics.ps1`](./Invoke-HelpdeskDiagnostics.ps1) | Non-destructive 1st-level triage script collecting OS build, uptime, `C:` disk health, IPv4/Gateway/DNS, and DNS/TCP reachability into a ticket-ready summary (or JSON). |
| [`Get-ITSupportCheatSheet.ps1`](./Get-ITSupportCheatSheet.ps1) | Interactive PowerShell terminal reference covering AD hierarchy (AGDLP), German/English helpdesk vocabulary, Windows/network CLI commands, and enterprise GPO rules. |
| [`AD_Troubleshooting_Runbook.md`](./AD_Troubleshooting_Runbook.md) | Concise runbook for Active Directory user lifecycle management, Event ID `4740` account lockout investigations, and daily PowerShell/CLI commands. |

## Usage

```powershell
# Run full 1st-level workstation & network triage (ticket-ready output)
.\04-it-support-powershell-toolkit\Invoke-HelpdeskDiagnostics.ps1

# Fast offline/local check or structured JSON output for automation
.\04-it-support-powershell-toolkit\Invoke-HelpdeskDiagnostics.ps1 -SkipNetwork
.\04-it-support-powershell-toolkit\Invoke-HelpdeskDiagnostics.ps1 -AsJson

# Open interactive Active Directory & German/English helpdesk cheat sheet
.\04-it-support-powershell-toolkit\Get-ITSupportCheatSheet.ps1 -Section All
.\04-it-support-powershell-toolkit\Get-ITSupportCheatSheet.ps1 -Section Vocab
```

## Highlights
- **Zero destructive actions:** Strictly read-only diagnostic checks safe for live user endpoints.
- **Ticket-ready output:** Formats system and network health cleanly for Jira Service Management / ServiceNow escalation notes.
- **Enterprise Service Desk alignment:** Covers Active Directory (`ADUC`, `Event ID 4740`, `AGDLP`), Windows CLI diagnostics (`ipconfig`, `nslookup`, `gpupdate`, `sfc`), and German/English support terminology.
