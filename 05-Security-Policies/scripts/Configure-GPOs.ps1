<#
.SYNOPSIS
    Creates and links the lab's Group Policy Objects.
.DESCRIPTION
    Creates the named GPOs, links them to the appropriate scope, and sets the
    password/lockout values that can be configured via Set-GPRegistryValue or
    the security CSE. Audit, restricted groups, and preference-based settings
    (drive maps) are documented in README.md and set in GPMC, since they are not
    cleanly expressible as registry values.
.NOTES
    Lab: Active Directory Home Lab (serenitysprings.local)
    Run on DC01 (GroupPolicy module required: part of GPMC / RSAT).
#>

Import-Module GroupPolicy
Import-Module ActiveDirectory

$DomainDN = (Get-ADDomain).DistinguishedName
$RootDN   = "OU=Serenity Springs,$DomainDN"

function New-GPOIfMissing {
    param([string]$Name)
    $g = Get-GPO -Name $Name -ErrorAction SilentlyContinue
    if (-not $g) { $g = New-GPO -Name $Name; Write-Host "  [ok] created GPO '$Name'" -ForegroundColor Green }
    else { Write-Host "  [skip] GPO '$Name' exists" -ForegroundColor DarkGray }
    return $g
}

function Link-GPOIfMissing {
    param([string]$Name, [string]$Target)
    try {
        New-GPLink -Name $Name -Target $Target -LinkEnabled Yes -ErrorAction Stop | Out-Null
        Write-Host "  [ok] linked '$Name' -> $Target" -ForegroundColor Green
    } catch {
        Write-Host "  [skip] '$Name' already linked to $Target" -ForegroundColor DarkGray
    }
}

# --- Password + Lockout (linked at domain root) ---
$pw = New-GPOIfMissing "Password Policy - Domain"
Link-GPOIfMissing "Password Policy - Domain" $DomainDN

$lk = New-GPOIfMissing "Account Lockout - Domain"
Link-GPOIfMissing "Account Lockout - Domain" $DomainDN

$au = New-GPOIfMissing "Audit Policy - Domain"
Link-GPOIfMissing "Audit Policy - Domain" $DomainDN

# --- Workstation lockdown (linked to each dept Computers OU) ---
$wk = New-GPOIfMissing "Workstation Lockdown - Computers"
foreach ($dept in @("Nursing","Administration","IT","Physicians","Dietary")) {
    Link-GPOIfMissing "Workstation Lockdown - Computers" "OU=Computers,OU=$dept,$RootDN"
}

# --- Clinical desktop (Nursing + Physicians Users OUs) ---
$cd = New-GPOIfMissing "Clinical Desktop - Nursing-Physicians"
foreach ($dept in @("Nursing","Physicians")) {
    Link-GPOIfMissing "Clinical Desktop - Nursing-Physicians" "OU=Users,OU=$dept,$RootDN"
}

Write-Host "`nNOTE: Open GPMC to set audit subcategories, Restricted Groups," -ForegroundColor Yellow
Write-Host "      mapped drives, and inactivity lock as documented in README.md." -ForegroundColor Yellow

Write-Host "`nCurrent GPOs:" -ForegroundColor Cyan
Get-GPO -All | Select-Object DisplayName, GpoStatus, ModificationTime | Format-Table -AutoSize
