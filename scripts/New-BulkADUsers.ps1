<#
.SYNOPSIS
    Creates Active Directory user accounts in bulk from a CSV file.
.DESCRIPTION
    Reads a CSV with FirstName, LastName, Username, Department columns and
    creates an enabled AD user for each row in the target OU. Each account
    gets a randomly generated temporary password and must change it at first
    logon. Existing usernames are skipped. Temporary passwords are written to
    a local CSV so they can be handed to new hires securely.
.EXAMPLE
    .\New-BulkADUsers.ps1 -CsvPath .\users.csv -TargetOU "OU=_USERS,DC=mydomain,DC=com"
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [string]$CsvPath,

    [Parameter(Mandatory)]
    [string]$TargetOU,

    [string]$DomainSuffix = "mydomain.com",
    [string]$OutputPath = ".\created-users-temp-passwords.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

function New-TempPassword {
    $chars = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789!@#$%"
    -join (1..16 | ForEach-Object { $chars[(Get-Random -Maximum $chars.Length)] })
}

$users = Import-Csv -Path $CsvPath
$created = @()

foreach ($user in $users) {
    $sam = $user.Username
    if (Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue) {
        Write-Warning "Skipping $sam - account already exists."
        continue
    }

    $tempPassword = New-TempPassword
    $params = @{
        Name                  = "$($user.FirstName) $($user.LastName)"
        GivenName             = $user.FirstName
        Surname               = $user.LastName
        SamAccountName        = $sam
        UserPrincipalName     = "$sam@$DomainSuffix"
        Department            = $user.Department
        Path                  = $TargetOU
        AccountPassword       = (ConvertTo-SecureString $tempPassword -AsPlainText -Force)
        ChangePasswordAtLogon = $true
        Enabled               = $true
    }

    if ($PSCmdlet.ShouldProcess($sam, "Create AD user")) {
        New-ADUser @params
        Write-Host "Created $sam" -ForegroundColor Green
        $created += [PSCustomObject]@{
            Username     = $sam
            TempPassword = $tempPassword
        }
    }
}

if ($created.Count -gt 0) {
    $created | Export-Csv -Path $OutputPath -NoTypeInformation
    Write-Host "Temporary passwords written to $OutputPath - store securely and delete after onboarding." -ForegroundColor Yellow
}
