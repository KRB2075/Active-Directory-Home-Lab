# 06 - Troubleshooting

Real labs break. This section documents the issues hit while building Serenity Springs and the systematic way each was diagnosed and resolved — which is exactly the skill a help desk / sysadmin role is hiring for.

Each entry follows the same format: **Symptom → Diagnosis → Resolution → Lesson.**

---

## Issue 1 — Client can't join the domain ("domain not found")

**Symptom:** `Add-Computer` on CLIENT01 failed with *"An Active Directory domain controller for the domain serenitysprings.local could not be contacted."*

**Diagnosis:** CLIENT01's DNS was still pointing at a public resolver (8.8.8.8) from the temporary internet test. A client can only find a DC by asking the *domain's* DNS for the relevant SRV records.

```powershell
ipconfig /all                       # DNS server showed 8.8.8.8, not 10.0.0.10
nslookup serenitysprings.local      # failed
```

**Resolution:** Released/renewed DHCP so the client picked up DC01 (`10.0.0.10`) as DNS via scope option 006, then retried the join:

```powershell
ipconfig /renew
nslookup -type=SRV _ldap._tcp.dc._msdcs.serenitysprings.local   # now resolves
```

**Lesson:** 90% of "can't join the domain" problems are DNS. Always confirm the client's DNS server is the DC before touching anything else.

---

## Issue 2 — Client gets an APIPA address (169.254.x.x)

**Symptom:** CLIENT01 came up with a `169.254.*` address and no connectivity.

**Diagnosis:** No DHCP lease was being issued. Two possible causes: VirtualBox's own NAT DHCP was competing, or the DHCP server wasn't authorized in AD.

```powershell
# On DC01
Get-DhcpServerInDC                  # confirm authorized
Get-DhcpServerv4Scope               # confirm scope Active
```

**Resolution:** VirtualBox's built-in DHCP for the NAT network was still enabled. Disabled it in the Network Manager (DHCP unchecked), confirmed DC01's DHCP was authorized, then renewed on the client.

**Lesson:** Only one DHCP server per subnet. In a virtual lab the hypervisor's DHCP is the usual culprit.

---

## Issue 3 — DCPROMO succeeded but DNS won't resolve externally

**Symptom:** Domain resolution worked, but `Resolve-DnsName google.com` failed from DC01.

**Diagnosis:** The DC's DNS had no forwarder, so it couldn't resolve names outside its own zones.

**Resolution:** Added a public forwarder so the DC resolves the domain locally and forwards everything else:

```powershell
Add-DnsServerForwarder -IPAddress 8.8.8.8, 1.1.1.1
Clear-DnsServerCache
Resolve-DnsName google.com           # now resolves
```

**Lesson:** A DC's DNS authoritatively answers for its own zones and *forwards* the rest. Without a forwarder, internal works but the internet doesn't.

---

## Issue 4 — New users can't log in ("must change password")

**Symptom:** Bulk-created users were rejected at first logon.

**Diagnosis:** Not actually an error — `New-BulkUsers.ps1` sets `-ChangePasswordAtLogon $true`, so the first logon *requires* setting a new password that meets the 14-char complexity policy.

**Resolution:** Documented the expected first-logon flow; confirmed the temporary password `Welcome2Serenity!` works and the forced change succeeds with a compliant new password.

**Lesson:** Distinguish *expected behavior* from *bugs*. Forcing a password change at first logon is correct security design, not a failure.

---

## Issue 5 — GPO not applying to a workstation

**Symptom:** The screen-lock and lockdown settings weren't taking effect on CLIENT01.

**Diagnosis:** The computer object was still in the default `Computers` container, not in an OU the GPO was linked to.

```powershell
gpresult /r                          # "Workstation Lockdown" absent from applied list
Get-ADComputer CLIENT01 | Select DistinguishedName   # showed CN=Computers, not the OU
```

**Resolution:** Moved the computer object into `OU=Computers,OU=IT,...` and refreshed:

```powershell
Move-ADObject (Get-ADComputer CLIENT01).DistinguishedName `
  -TargetPath "OU=Computers,OU=IT,OU=Serenity Springs,DC=serenitysprings,DC=local"
gpupdate /force
```

**Lesson:** GPOs apply by *link scope*. Objects sitting in the default containers receive only domain-linked policies. Move them into the right OU.

---

## Issue 6 — Time skew / Kerberos errors after a snapshot restore

**Symptom:** After rolling DC01 back to a snapshot, the client threw Kerberos errors and logons failed intermittently.

**Diagnosis:** Restoring a snapshot reverted the system clock; Kerberos rejects tickets when client/server time differ by more than 5 minutes.

**Resolution:** Resynced time on the DC (the authoritative time source for the domain) and the client:

```powershell
w32tm /resync /force                 # on DC01
w32tm /resync /force                 # on CLIENT01
```

**Lesson:** Kerberos is time-sensitive. Snapshot restores and paused VMs are classic causes of clock drift in labs.

---

## General Diagnostic Toolkit

| Command | Use |
|---------|-----|
| `dcdiag /v` | End-to-end DC health check |
| `ipconfig /all` | Verify IP, DNS, suffix |
| `nslookup` | Test name resolution / SRV records |
| `gpresult /r` and `/h` | Which GPOs applied and why |
| `Get-EventLog System -Newest 20` | Recent system events |
| `repadmin /replsummary` | Replication health (multi-DC) |
| `w32tm /query /status` | Time service status |

---

## Next Step

See [screenshots](../screenshots) for visual documentation of these resolutions and the working environment.
