<#
.SYNOPSIS
    Bulk-creates AD user accounts from a CSV.
.DESCRIPTION
    Reads staff.csv (FirstName, LastName, Department, Title) and for each row:
      - builds UPN/sAMAccountName as firstinitial+lastname (lowercase)
      - creates the user in OU=Users,OU=<Department>,OU=Serenity Springs
      - sets a temporary password, enabled, must-change-at-next-logon
      - adds the user to SG-<Department>
    Idempotent — skips accounts that already exist.
.PARAMETER CsvPath
    Path to the staff CSV. Defaults to .\staff.csv next to this script.
.EXAMPLE
    .\New-BulkUsers.ps1 -CsvPath .\staff.csv
.NOTES
    Lab: Active Directory Home Lab (serenitysprings.local)
    Run on DC01 after Create-OUs.ps1 and Create-Groups.ps1.
#>

param(
    [string]$CsvPath = (Join-Path $PSScriptRoot "staff.csv"),
    [string]$TempPassword = "Welcome2Serenity!"
)

Import-Module ActiveDirectory

$DomainDN  = (Get-ADDomain).DistinguishedName
$DnsRoot   = (Get-ADDomain).DNSRoot                  # serenitysprings.local
$RootDN    = "OU=Serenity Springs,$DomainDN"
$SecurePwd = ConvertTo-SecureString $TempPassword -AsPlainText -Force

if (-not (Test-Path $CsvPath)) { throw "CSV not found: $CsvPath" }
$staff = Import-Csv $CsvPath

foreach ($p in $staff) {
    $sam = ($p.FirstName.Substring(0,1) + $p.LastName).ToLower() -replace '[^a-z0-9]',''
    $upn = "$sam@$DnsRoot"
    $ou  = "OU=Users,OU=$($p.Department),$RootDN"
    $grp = "SG-$($p.Department)"

    if (Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue) {
        Write-Host "  [skip] $sam already exists" -ForegroundColor DarkGray
        continue
    }

    New-ADUser `
        -Name "$($p.FirstName) $($p.LastName)" `
        -GivenName $p.FirstName -Surname $p.LastName `
        -SamAccountName $sam -UserPrincipalName $upn `
        -DisplayName "$($p.FirstName) $($p.LastName)" `
        -Title $p.Title -Department $p.Department -Company "Serenity Springs" `
        -Path $ou `
        -AccountPassword $SecurePwd `
        -ChangePasswordAtLogon $true `
        -Enabled $true

    Add-ADGroupMember -Identity $grp -Members $sam
    Write-Host "  [ok]   $sam -> $($p.Department) ($grp)" -ForegroundColor Green
}

Write-Host "`nProvisioning complete." -ForegroundColor Cyan
Get-ADUser -Filter * -SearchBase $RootDN -Properties Department, Title |
    Select-Object Name, SamAccountName, Department, Title | Sort-Object Department |
    Format-Table -AutoSize
