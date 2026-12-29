<#
.SYNOPSIS
    Reports users whose passwords expire within the next X days.
.DESCRIPTION
    Uses the msDS-UserPasswordExpiryTimeComputed attribute so the result
    respects fine-grained password policies, not just the domain default.
    Useful for warning users before lockouts generate help-desk tickets.
.EXAMPLE
    .\Get-PasswordExpiryReport.ps1 -DaysAhead 14
#>
[CmdletBinding()]
param(
    [int]$DaysAhead = 14
)

Import-Module ActiveDirectory -ErrorAction Stop

$now = Get-Date
$limit = $now.AddDays($DaysAhead)

Get-ADUser -Filter { Enabled -eq $true -and PasswordNeverExpires -eq $false } `
    -Properties msDS-UserPasswordExpiryTimeComputed, Department |
    ForEach-Object {
        $expiry = [DateTime]::FromFileTime($_.'msDS-UserPasswordExpiryTimeComputed')
        if ($expiry -ge $now -and $expiry -le $limit) {
            [PSCustomObject]@{
                Username   = $_.SamAccountName
                Name       = $_.Name
                Department = $_.Department
                Expires    = $expiry
                DaysLeft   = [math]::Round(($expiry - $now).TotalDays, 1)
            }
        }
    } | Sort-Object Expires | Format-Table -AutoSize
