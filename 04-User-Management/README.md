# 04 - User Management

This section builds the Organizational Unit (OU) tree, creates department security groups, and bulk-provisions ~30 user accounts from a CSV using PowerShell — the way a real admin onboards staff instead of clicking through ADUC one account at a time.

Scripts referenced here live in [`scripts/`](./scripts). The source data is [`scripts/staff.csv`](./scripts/staff.csv).

---

## Step 1 — Build the OU Structure

`Create-OUs.ps1` creates the top-level `Serenity Springs` OU and a `Users` + `Computers` child OU under each department.

```powershell
.\scripts\Create-OUs.ps1
```

Resulting tree:

```
serenitysprings.local
└── Serenity Springs
    ├── Nursing        (Users, Computers)
    ├── Administration (Users, Computers)
    ├── IT             (Users, Computers)
    ├── Physicians     (Users, Computers)
    └── Dietary        (Users, Computers)
```

Verify:

```powershell
Get-ADOrganizationalUnit -Filter * -SearchBase "OU=Serenity Springs,DC=serenitysprings,DC=local" |
  Select-Object Name, DistinguishedName
```

---

## Step 2 — Create Department Security Groups

`Create-Groups.ps1` creates one global security group per department inside that department's OU.

```powershell
.\scripts\Create-Groups.ps1
```

| Group | Scope | Located in |
|-------|-------|-----------|
| `SG-Nursing` | Global / Security | Nursing OU |
| `SG-Administration` | Global / Security | Administration OU |
| `SG-IT` | Global / Security | IT OU |
| `SG-Physicians` | Global / Security | Physicians OU |
| `SG-Dietary` | Global / Security | Dietary OU |

---

## Step 3 — Bulk-Create Users from CSV

`New-BulkUsers.ps1` reads `staff.csv`, creates each account in the correct department `Users` OU, sets a temporary password (must change at next logon), and adds the user to their department security group.

```powershell
.\scripts\New-BulkUsers.ps1 -CsvPath .\scripts\staff.csv
```

Each user is created with:
- **UPN** `firstinitial+lastname@serenitysprings.local` (e.g. `jsmith@...`)
- **sAMAccountName** matching the UPN prefix
- Temporary password `Welcome2Serenity!` with **change-at-next-logon** enforced
- Department, title, and group membership populated from the CSV

Verify after running:

```powershell
Get-ADUser -Filter * -SearchBase "OU=Serenity Springs,DC=serenitysprings,DC=local" -Properties Department |
  Select-Object Name, SamAccountName, Department | Sort-Object Department
```

---

## Step 4 — Join CLIENT01 to the Domain

On CLIENT01 (elevated PowerShell):

```powershell
Add-Computer -DomainName "serenitysprings.local" `
  -Credential (Get-Credential SERENITYSPRINGS\Administrator) -Restart
```

After reboot, log in as a domain user (e.g. `jsmith`). The first logon forces a password change (the policy from section 05).

**Move the computer object into the right OU** (from DC01):

```powershell
$pc = Get-ADComputer CLIENT01
Move-ADObject -Identity $pc.DistinguishedName `
  -TargetPath "OU=Computers,OU=IT,OU=Serenity Springs,DC=serenitysprings,DC=local"
```

---

## Group Membership Matrix

| Department | Sample roles | Security group | Typical access |
|-----------|--------------|----------------|----------------|
| Nursing | RN, LPN, CNA | `SG-Nursing` | Nursing share, EHR (read/write care notes) |
| Administration | Office mgr, billing, reception | `SG-Administration` | Admin/billing share |
| IT | IT admin, help desk | `SG-IT` | All shares (support), local admin on workstations |
| Physicians | MD, NP, PA | `SG-Physicians` | Clinical share, orders |
| Dietary | Dietary mgr, kitchen staff | `SG-Dietary` | Dietary/menu share |

Access is granted **only** through group membership — no per-user ACLs. Onboarding = add to group; offboarding = disable account + remove from groups.

---

## Next Step

With users and groups in place, continue to [05-Security-Policies](../05-Security-Policies) to lock the environment down with Group Policy.
