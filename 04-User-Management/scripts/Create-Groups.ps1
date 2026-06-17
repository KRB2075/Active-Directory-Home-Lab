<#
.SYNOPSIS
    Creates one global security group per department.
.DESCRIPTION
    Creates SG-<Department> inside each department OU. Idempotent.
.NOTES
    Lab: Active Directory Home Lab (serenitysprings.local)
    Run on DC01 after Create-OUs.ps1.
#>

Import-Module ActiveDirectory

$DomainDN = (Get-ADDomain).DistinguishedName
$RootDN   = "OU=Serenity Springs,$DomainDN"
$Departments = @("Nursing","Administration","IT","Physicians","Dietary")

foreach ($dept in $Departments) {
    $groupName = "SG-$dept"
    $path      = "OU=$dept,$RootDN"

    if (Get-ADGroup -Filter "Name -eq '$groupName'" -ErrorAction SilentlyContinue) {
        Write-Host "  [skip] $groupName already exists" -ForegroundColor DarkGray
    } else {
        New-ADGroup -Name $groupName `
            -GroupScope Global -GroupCategory Security `
            -Path $path `
            -Description "$dept department staff"
        Write-Host "  [ok]   created $groupName in $path" -ForegroundColor Green
    }
}

Write-Host "`nGroups:" -ForegroundColor Cyan
Get-ADGroup -Filter "Name -like 'SG-*'" | Select-Object Name, GroupScope, DistinguishedName |
    Format-Table -AutoSize
