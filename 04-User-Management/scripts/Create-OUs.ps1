<#
.SYNOPSIS
    Builds the Serenity Springs OU structure.
.DESCRIPTION
    Creates a top-level "Serenity Springs" OU and, under each department,
    a "Users" and "Computers" child OU. Idempotent — skips OUs that exist.
.NOTES
    Lab: Active Directory Home Lab (serenitysprings.local)
    Run on DC01 in an elevated PowerShell session.
#>

Import-Module ActiveDirectory

$DomainDN   = (Get-ADDomain).DistinguishedName          # DC=serenitysprings,DC=local
$RootName   = "Serenity Springs"
$RootDN     = "OU=$RootName,$DomainDN"
$Departments = @("Nursing","Administration","IT","Physicians","Dietary")

function New-OUIfMissing {
    param([string]$Name, [string]$Path)
    $dn = "OU=$Name,$Path"
    if (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$dn'" -ErrorAction SilentlyContinue) {
        Write-Host "  [skip] $dn already exists" -ForegroundColor DarkGray
    } else {
        New-ADOrganizationalUnit -Name $Name -Path $Path -ProtectedFromAccidentalDeletion $true
        Write-Host "  [ok]   created $dn" -ForegroundColor Green
    }
}

Write-Host "Creating top-level OU..." -ForegroundColor Cyan
New-OUIfMissing -Name $RootName -Path $DomainDN

Write-Host "Creating department OUs..." -ForegroundColor Cyan
foreach ($dept in $Departments) {
    New-OUIfMissing -Name $dept -Path $RootDN
    $deptDN = "OU=$dept,$RootDN"
    New-OUIfMissing -Name "Users"     -Path $deptDN
    New-OUIfMissing -Name "Computers" -Path $deptDN
}

Write-Host "`nDone. OU structure:" -ForegroundColor Cyan
Get-ADOrganizationalUnit -Filter * -SearchBase $RootDN |
    Select-Object Name, DistinguishedName | Sort-Object DistinguishedName | Format-Table -AutoSize
