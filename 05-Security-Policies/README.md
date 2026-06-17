# 05 - Security Policies

This section hardens the domain with Group Policy. The goal is a defensible baseline appropriate for a healthcare facility handling sensitive data: strong authentication, account lockout, audit logging, restricted local admin, and a locked-down clinical workstation experience.

GPOs are created and linked with the [`Configure-GPOs.ps1`](./scripts/Configure-GPOs.ps1) helper, then specific settings are tuned in the GPMC (documented below).

---

## GPO Plan

| GPO | Linked to | Purpose |
|-----|-----------|---------|
| `Password Policy – Domain` | Domain root | Length, complexity, age, history |
| `Account Lockout – Domain` | Domain root | Lockout threshold/duration |
| `Audit Policy – Domain` | Domain root | Logon, account mgmt, object access auditing |
| `Workstation Lockdown – Computers` | each dept `Computers` OU | Screen lock, no local admin, USB control |
| `Clinical Desktop – Nursing/Physicians` | Nursing + Physicians `Users` OUs | Mapped drives, restricted Control Panel |

> Default Domain Policy carries password/lockout in production too, but creating **dedicated, well-named GPOs** makes intent explicit and is better portfolio practice.

---

## 1. Password Policy

Settings under *Computer Configuration → Policies → Windows Settings → Security Settings → Account Policies → Password Policy*:

| Setting | Value | Rationale |
|---------|-------|-----------|
| Enforce password history | 24 passwords | Prevents reuse |
| Maximum password age | 90 days | Forces rotation |
| Minimum password age | 1 day | Stops cycling back to an old password |
| Minimum password length | 14 characters | Modern NIST-aligned length |
| Complexity requirements | Enabled | Mixed character classes |
| Store passwords reversible encryption | Disabled | Never store recoverable passwords |

---

## 2. Account Lockout Policy

*Account Policies → Account Lockout Policy*:

| Setting | Value | Rationale |
|---------|-------|-----------|
| Account lockout threshold | 5 invalid attempts | Blunts brute-force/password spraying |
| Account lockout duration | 15 minutes | Auto-recovers without help desk |
| Reset lockout counter after | 15 minutes | Rolling window |

---

## 3. Audit Policy

*Security Settings → Advanced Audit Policy Configuration*. Capturing these supports incident investigation and HIPAA accountability:

| Category | Setting | Success | Failure |
|----------|---------|---------|---------|
| Logon/Logoff | Logon | ✔ | ✔ |
| Account Logon | Credential Validation | ✔ | ✔ |
| Account Management | User Account Management | ✔ | ✔ |
| Account Management | Security Group Management | ✔ | ✔ |
| Object Access | File System (on protected shares) | ✔ | ✔ |
| Policy Change | Audit Policy Change | ✔ | ✔ |

Failed logons (Event ID 4625), account changes (4720/4722/4725/4726), and group changes (4728/4732) are the high-value events to watch.

---

## 4. Workstation Lockdown (Computer policy)

Linked to each department's `Computers` OU:

| Setting | Value |
|---------|-------|
| Interactive logon: machine inactivity limit | 600 sec (auto-lock after 10 min) |
| Restricted Groups → local Administrators | `SERENITYSPRINGS\SG-IT` only |
| Removable storage access (USB write) | Denied for non-IT |
| Windows Firewall | On for all profiles |

Restricted Groups is the key control: it guarantees **only IT staff** are local admins on workstations, removing any accounts a user might have added.

---

## 5. Clinical Desktop (User policy)

Linked to Nursing and Physicians `Users` OUs:

| Setting | Value |
|---------|-------|
| Mapped drive | `S:` → `\\DC01\Shared` (Group Policy Preferences) |
| Hide specified Control Panel items | Network, system admin applets |
| Prohibit access to Command Prompt | Enabled (non-IT) |
| Screen saver / lock | 10 min, password required |

---

## Apply and Verify

After creating/linking GPOs, force a refresh and confirm application.

On a client:

```powershell
gpupdate /force
gpresult /r            # lists applied GPOs for the current user/computer
gpresult /h gp.html    # full HTML report
```

On DC01:

```powershell
Get-GPO -All | Select-Object DisplayName, GpoStatus
Get-GPInheritance -Target "OU=Computers,OU=Nursing,OU=Serenity Springs,DC=serenitysprings,DC=local"
```

**Test it works:** lock the screen and confirm it requires a password; try to log in with 5 wrong passwords and confirm lockout; as a non-IT user confirm Command Prompt is blocked.

---

## Next Step

With policies enforced, continue to [06-Troubleshooting](../06-Troubleshooting) for the issues hit during the build and how they were resolved.
