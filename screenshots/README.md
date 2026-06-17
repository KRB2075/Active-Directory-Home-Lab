# Screenshots

Visual documentation makes a portfolio repo credible — it proves you actually built and operated the environment, not just wrote about it. As you run through the lab, capture the screenshots below and drop them in this folder using the suggested filenames. Then link them from the section READMEs (e.g. `![DC promotion](../screenshots/03-02-dcpromo-success.png)`).

> **Privacy:** crop or blur anything you don't want public (real product keys, host machine details). The lab uses fictional names, so the staff list is safe to show.

---

## Suggested Capture List

### 02 - Environment Setup
- `02-01-natnetwork-config.png` — VirtualBox NAT Network settings (LabNet, 10.0.0.0/24, DHCP disabled)
- `02-02-dc01-static-ip.png` — `Get-NetIPConfiguration` showing 10.0.0.10
- `02-03-snapshot-pre-promotion.png` — the Pre-Promotion snapshot

### 03 - AD Configuration
- `03-01-addsforest-running.png` — `Install-ADDSForest` progress / completion
- `03-02-getaddomain.png` — `Get-ADDomain` output for serenitysprings.local
- `03-03-dns-zones.png` — DNS Manager showing forward + reverse zones
- `03-04-dhcp-scope.png` — DHCP scope 10.0.0.100–200 active
- `03-05-client-lease.png` — client `ipconfig /all` with leased address + correct DNS

### 04 - User Management
- `04-01-ou-structure.png` — ADUC tree showing the department OUs
- `04-02-bulk-users.png` — `New-BulkUsers.ps1` output / users in ADUC
- `04-03-security-groups.png` — SG-* groups with members
- `04-04-domain-join.png` — CLIENT01 successfully joined to the domain

### 05 - Security Policies
- `05-01-gpo-list.png` — GPMC showing the five GPOs
- `05-02-password-policy.png` — password policy settings
- `05-03-gpresult.png` — `gpresult /r` showing applied policies on the client
- `05-04-lockout-test.png` — account lockout after failed logons

### 06 - Troubleshooting
- `06-01-dns-fix.png` — before/after of the DNS resolution fix
- `06-02-dcdiag.png` — `dcdiag` passing

---

## How to Capture Cleanly

- **Windows Snipping Tool** (`Win + Shift + S`) for region grabs.
- For PowerShell output, screenshot the whole window including the command typed — it shows context.
- Name files with the `section-order-description.png` pattern so they sort naturally.
- Keep images under ~500 KB (PNG is fine) so the repo stays lightweight.
