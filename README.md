# PowerShell Active Directory Toolkit

A collection of PowerShell scripts for everyday Active Directory administration, built and tested against my [Active Directory Home Lab](https://github.com/adriands95/Active-Directory-Home-Lab) (Windows Server 2019 domain controller, `mydomain.com`).

These scripts automate the repetitive tasks an IT support / sysadmin handles weekly: onboarding users in bulk, finding stale accounts before they become a security risk, and reporting on password expiry and account lockouts.

## Scripts

| Script | What it does |
|---|---|
| [`New-BulkADUsers.ps1`](scripts/New-BulkADUsers.ps1) | Creates AD user accounts in bulk from a CSV file, into a target OU, with generated temporary passwords and forced change at next logon |
| [`Get-StaleADAccounts.ps1`](scripts/Get-StaleADAccounts.ps1) | Reports enabled user accounts that have not logged on in X days (default 90) — candidates for review/disable |
| [`Disable-StaleADAccounts.ps1`](scripts/Disable-StaleADAccounts.ps1) | Disables stale accounts from the report above, with `-WhatIf` support and a log file |
| [`Get-PasswordExpiryReport.ps1`](scripts/Get-PasswordExpiryReport.ps1) | Lists users whose passwords expire within X days (default 14), sorted by soonest |
| [`Get-LockedOutAccounts.ps1`](scripts/Get-LockedOutAccounts.ps1) | Lists currently locked-out accounts and, with `-Unlock`, unlocks them |
| [`Get-GroupMembershipReport.ps1`](scripts/Get-GroupMembershipReport.ps1) | Exports members of one or all security groups to CSV for access reviews |

## Requirements

- Windows Server with the **Active Directory module for PowerShell** (`RSAT-AD-PowerShell`), or a domain-joined workstation with RSAT installed
- Run from an account with permission to read/modify the target OUs
- PowerShell 5.1+

## Usage examples

```powershell
# Bulk-create users from CSV into the _USERS OU
.\scripts\New-BulkADUsers.ps1 -CsvPath .\examples\users-sample.csv -TargetOU "OU=_USERS,DC=mydomain,DC=com"

# Find accounts inactive for 90+ days
.\scripts\Get-StaleADAccounts.ps1 -DaysInactive 90

# Preview disabling stale accounts (no changes made)
.\scripts\Disable-StaleADAccounts.ps1 -DaysInactive 90 -WhatIf

# Passwords expiring in the next 14 days
.\scripts\Get-PasswordExpiryReport.ps1 -DaysAhead 14

# Who is locked out right now?
.\scripts\Get-LockedOutAccounts.ps1
```

## Safety notes

- Read-only report scripts never modify the directory.
- `Disable-StaleADAccounts.ps1` supports `-WhatIf` / `-Confirm` and writes a timestamped log of every account it disables, so changes are auditable and reversible.
- Bulk-created users get a randomly generated temporary password and must change it at first logon. Temporary passwords are written only to a local output file you control — treat it as sensitive and delete it after onboarding.

## Skills demonstrated

Active Directory administration • PowerShell scripting & automation • Identity lifecycle management (onboarding/offboarding) • Account security hygiene • CSV-driven provisioning • Reporting for access reviews
