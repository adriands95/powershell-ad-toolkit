<#
.SYNOPSIS
    Lists locked-out AD accounts and optionally unlocks them.
.DESCRIPTION
    Quick help-desk check for "I can't log in" tickets. With -Unlock,
    unlocks every account listed (supports -WhatIf).
.EXAMPLE
    .\Get-LockedOutAccounts.ps1
.EXAMPLE
    .\Get-LockedOutAccounts.ps1 -Unlock
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$Unlock
)

Import-Module ActiveDirectory -ErrorAction Stop

$locked = Search-ADAccount -LockedOut -UsersOnly

if (-not $locked) {
    Write-Host "No locked-out accounts." -ForegroundColor Green
    return
}

$locked | Select-Object SamAccountName, Name, LockedOut |
    Format-Table -AutoSize

if ($Unlock) {
    foreach ($user in $locked) {
        if ($PSCmdlet.ShouldProcess($user.SamAccountName, "Unlock AD account")) {
            Unlock-ADAccount -Identity $user.SamAccountName
            Write-Host "Unlocked $($user.SamAccountName)" -ForegroundColor Green
        }
    }
}
