<#
.SYNOPSIS
    Reports enabled AD user accounts that have not logged on recently.
.DESCRIPTION
    Finds enabled accounts whose LastLogonDate is older than the threshold
    (or that have never logged on and were created before the threshold).
    Stale enabled accounts are a security risk and should be reviewed,
    disabled, or removed. Read-only: this script changes nothing.
.EXAMPLE
    .\Get-StaleADAccounts.ps1 -DaysInactive 90
#>
[CmdletBinding()]
param(
    [int]$DaysInactive = 90,
    [string]$ExportCsv
)

Import-Module ActiveDirectory -ErrorAction Stop

$cutoff = (Get-Date).AddDays(-$DaysInactive)

$stale = Get-ADUser -Filter { Enabled -eq $true } -Properties LastLogonDate, Department, WhenCreated |
    Where-Object {
        ($_.LastLogonDate -and $_.LastLogonDate -lt $cutoff) -or
        (-not $_.LastLogonDate -and $_.WhenCreated -lt $cutoff)
    } |
    Select-Object SamAccountName, Name, Department, LastLogonDate, WhenCreated |
    Sort-Object LastLogonDate

if (-not $stale) {
    Write-Host "No stale accounts found (threshold: $DaysInactive days)." -ForegroundColor Green
    return
}

$stale | Format-Table -AutoSize
Write-Host "$($stale.Count) stale account(s) found." -ForegroundColor Yellow

if ($ExportCsv) {
    $stale | Export-Csv -Path $ExportCsv -NoTypeInformation
    Write-Host "Exported to $ExportCsv"
}
