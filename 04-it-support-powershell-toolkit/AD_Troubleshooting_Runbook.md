# Active Directory User Administration & Troubleshooting Runbook

Practical 1st- and 2nd-level Service Desk reference for managing Active Directory (AD) user lifecycles, diagnosing repeated account lockouts, and running fast CLI queries.

---

## 1. The User Account Lifecycle

Managing user accounts and permissions is one of the highest-frequency tasks on an enterprise IT Service Desk.

### Account Identifiers
- **User Logon Name (UPN — User Principal Name):** Modern email-style login (e.g., `a.rugero@corp.local`). Used for Windows 10/11 sign-ins, Microsoft 365, and Entra ID / SSO.
- **Pre-Windows 2000 Logon Name (`sAMAccountName`):** Legacy flat login name (e.g., `CORP\a.rugero`). Unique per domain, max 20 characters.
- **Display Name:** Full name shown in Microsoft Teams, Outlook, and corporate directories.

### Key Account Flags (ADUC)
- **User must change password at next logon:** Best practice for new accounts and after helpdesk password resets.
- **User cannot change password:** Reserved for shared/service accounts.
- **Password never expires:** Bypasses domain GPO max password age (e.g., 90 days) — restricted to service accounts.
- **Account is disabled:** Standard offboarding step (disable instead of immediate deletion to preserve audit trails and SIDs).

---

## 2. Troubleshooting Repeated Account Lockouts (Helpdesk Runbook)

**Typical Ticket:** *"My account keeps locking out every 5 minutes, even right after IT reset my password."*

### Root Causes
After a password change, devices or background services caching the **old password** keep retrying authentication until the domain GPO lockout threshold (commonly 5 attempts) triggers:
1. Mobile devices (smartphones/tablets) syncing Exchange mail or corporate Wi-Fi with the old password.
2. Stale entries in **Windows Credential Manager** or mapped network drives.
3. Scheduled tasks or Windows Services running under a personal user account instead of a managed service account.

### Step-by-Step Resolution Workflow
1. **Identify the Lockout Source:**
   - Check the Domain Controller Security Log via Event Viewer (`eventvwr.msc`) or PowerShell.
   - Filter for **Event ID `4740`** (*"A user account was locked out"*).
   - Read the **Caller Computer Name** field to pinpoint the exact machine or server sending bad credentials.
2. **Clear Cached Credentials on the Source Machine:**
   - Open **Windows Credential Manager** (`control keymgr.msc`) and remove stale corporate entries.
   - Re-authenticate active VPN clients, mapped drives, and mobile mail/Wi-Fi profiles.
3. **Unlock the Account:**
   - In ADUC: right-click user -> **Properties** -> **Account** tab -> check **Unlock account** -> **Apply**, or run `Unlock-ADAccount` via PowerShell.

---

## 3. Account Security Hardening

- **Logon Hours:** Restricts when contractors or shift accounts can sign in (e.g., Mon–Fri 08:00–18:00).
- **Logon Workstations (`LogonTo`):** Restricts privileged or kiosk accounts to specific computer objects (e.g., `PC-SUPPORT-01` only).
- **AGDLP Best Practice:** `Account -> Global Group -> Domain Local Group -> Permission` (assign permissions to groups, never directly to individual users).

---

## 4. Daily Service Desk CLI Reference

```cmd
:: Inspect account status, password expiry, and group memberships
net user a.rugero /domain
```

```powershell
# Check whether a user account is currently locked out
Get-ADUser -Identity "a.rugero" -Properties LockedOut, BadPwdCount |
    Select-Object Name, LockedOut, BadPwdCount

# List all currently locked accounts in the domain
Search-ADAccount -LockedOut | Format-Table Name, SamAccountName -AutoSize

# Unlock a locked account immediately
Unlock-ADAccount -Identity "a.rugero"
```
