<#
.SYNOPSIS
    Exports AD security group membership to CSV for access reviews.
.DESCRIPTION
    With -GroupName, exports members of a single group. Without it, exports
    members of every security group in the domain. Output is one row per
    group/member pair, ready for spreadsheet review or audit evidence.
.EXAMPLE
    .\Get-GroupMembershipReport.ps1 -GroupName "Domain Admins"
.EXAMPLE
    .\Get-GroupMembershipReport.ps1 -ExportCsv .\group-review.csv
#>
[CmdletBinding()]
param(
    [string]$GroupName,
    [string]$ExportCsv = ".\group-membership-report.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

$groups = if ($GroupName) {
    Get-ADGroup -Identity $GroupName
} else {
    Get-ADGroup -Filter { GroupCategory -eq 'Security' }
}

$report = foreach ($group in $groups) {
    Get-ADGroupMember -Identity $group -Recursive |
        Where-Object { $_.objectClass -eq 'user' } |
        ForEach-Object {
            [PSCustomObject]@{
                Group    = $group.Name
                Username = $_.SamAccountName
                Name     = $_.Name
            }
        }
}

$report | Export-Csv -Path $ExportCsv -NoTypeInformation
Write-Host "Exported $($report.Count) group membership(s) to $ExportCsv" -ForegroundColor Green
$report | Format-Table -AutoSize
