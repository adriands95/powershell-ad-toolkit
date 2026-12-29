<#
.SYNOPSIS
    Disables stale AD user accounts, with logging and -WhatIf support.
.DESCRIPTION
    Companion to Get-StaleADAccounts.ps1. Disables enabled accounts inactive
    longer than the threshold and writes a timestamped log of every change
    so the action is auditable and reversible. Always run with -WhatIf first.
.EXAMPLE
    .\Disable-StaleADAccounts.ps1 -DaysInactive 90 -WhatIf
.EXAMPLE
    .\Disable-StaleADAccounts.ps1 -DaysInactive 90
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [int]$DaysInactive = 90,
    [string]$LogPath = ".\disabled-accounts-$(Get-Date -Format 'yyyyMMdd-HHmmss').log"
)

Import-Module ActiveDirectory -ErrorAction Stop

$cutoff = (Get-Date).AddDays(-$DaysInactive)

$stale = Get-ADUser -Filter { Enabled -eq $true } -Properties LastLogonDate, WhenCreated |
    Where-Object {
        ($_.LastLogonDate -and $_.LastLogonDate -lt $cutoff) -or
        (-not $_.LastLogonDate -and $_.WhenCreated -lt $cutoff)
    }

if (-not $stale) {
    Write-Host "No stale accounts to disable." -ForegroundColor Green
    return
}

foreach ($user in $stale) {
    if ($PSCmdlet.ShouldProcess($user.SamAccountName, "Disable AD account")) {
        Disable-ADAccount -Identity $user.SamAccountName
        $line = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Disabled $($user.SamAccountName) (last logon: $($user.LastLogonDate))"
        Add-Content -Path $LogPath -Value $line
        Write-Host $line -ForegroundColor Yellow
    }
}

Write-Host "Done. Log written to $LogPath"
