# 03 - AD Configuration

This section promotes DC01 into a domain controller and stands up the three core infrastructure roles: **AD Domain Services (AD DS)**, **DNS**, and **DHCP**. By the end, `serenitysprings.local` exists, DNS resolves the domain, and clients can lease addresses automatically.

All commands run in an **elevated PowerShell** on DC01.

---

## Step 1 — Install the AD DS Role

```powershell
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
```

This installs AD DS and the management tools (ADUC, ADAC, AD PowerShell module). It does **not** yet make the server a DC — that's the promotion step.

---

## Step 2 — Promote to a Domain Controller (create a new forest)

```powershell
Import-Module ADDSDeployment

Install-ADDSForest `
  -DomainName "serenitysprings.local" `
  -DomainNetbiosName "SERENITYSPRINGS" `
  -ForestMode "WinThreshold" `
  -DomainMode "WinThreshold" `
  -InstallDns:$true `
  -DatabasePath "C:\Windows\NTDS" `
  -SysvolPath "C:\Windows\SYSVOL" `
  -LogPath "C:\Windows\NTDS" `
  -NoRebootOnCompletion:$false `
  -Force:$true
```

- `-InstallDns:$true` installs and configures the DNS role automatically — the forest needs DNS, so AD wires it up.
- `WinThreshold` = the Windows Server 2016+ functional level (highest available for 2022 without a 2025 schema).
- You'll be prompted for the **Directory Services Restore Mode (DSRM)** password — record it; it's needed for AD recovery.

The server reboots automatically. After reboot, log in as `SERENITYSPRINGS\Administrator`.

**Verify the promotion**

```powershell
Get-ADDomain               # shows serenitysprings.local
Get-ADForest               # forest details
Get-Service ADWS,NTDS,DNS  # all should be Running
```

---

## Step 3 — Validate DNS

The promotion creates a forward lookup zone for the domain. Confirm it and add a reverse zone (good practice, helps tools that do reverse lookups).

```powershell
# Forward zone should already exist
Get-DnsServerZone

# Create a reverse lookup zone for 10.0.0.0/24
Add-DnsServerPrimaryZone -NetworkId "10.0.0.0/24" -ReplicationScope "Domain"

# Test resolution
Resolve-DnsName serenitysprings.local
nslookup dc01.serenitysprings.local
```

> The single most common AD problem is DNS. If clients can't resolve the domain, they can't find the DC, and nothing else works. Every client must use **10.0.0.10** as its DNS server — never a public resolver like 8.8.8.8.

---

## Step 4 — Install and Authorize DHCP

```powershell
# Install the role
Install-WindowsFeature -Name DHCP -IncludeManagementTools

# Authorize the DHCP server in AD (required before it will hand out leases)
Add-DhcpServerInDC -DnsName "dc01.serenitysprings.local" -IPAddress 10.0.0.10

# Tell the post-install wizard it's done (clears the Server Manager flag)
Set-ItemProperty -Path HKLM:\SOFTWARE\Microsoft\ServerManager\Roles\12 `
  -Name ConfigurationState -Value 2
```

**Create the scope**

```powershell
Add-DhcpServerv4Scope -Name "Serenity-LAN" `
  -StartRange 10.0.0.100 -EndRange 10.0.0.200 `
  -SubnetMask 255.255.255.0 -State Active

# Scope options: gateway (003) and DNS (006) + DNS domain (015)
Set-DhcpServerv4OptionValue -ScopeId 10.0.0.0 `
  -Router 10.0.0.1 `
  -DnsServer 10.0.0.10 `
  -DnsDomain "serenitysprings.local"
```

**Verify**

```powershell
Get-DhcpServerv4Scope
Get-DhcpServerv4OptionValue -ScopeId 10.0.0.0
```

---

## Step 5 — Confirm a Client Gets a Lease

On **CLIENT01**, ensure the adapter is set to automatic, then:

```powershell
ipconfig /release
ipconfig /renew
ipconfig /all
```

Expected results:
- IPv4 address in `10.0.0.100`–`10.0.0.200`
- DNS server `10.0.0.10`
- Connection-specific suffix `serenitysprings.local`

Back on DC01, confirm the lease is recorded:

```powershell
Get-DhcpServerv4Lease -ScopeId 10.0.0.0
```

---

## Configuration Summary

| Role | Key setting | Value |
|------|-------------|-------|
| AD DS | Forest / domain | `serenitysprings.local` |
| AD DS | NetBIOS name | `SERENITYSPRINGS` |
| AD DS | Functional level | Windows Server 2016 (`WinThreshold`) |
| DNS | Forward zone | `serenitysprings.local` |
| DNS | Reverse zone | `0.0.10.in-addr.arpa` |
| DHCP | Scope | `10.0.0.100`–`10.0.0.200` /24 |
| DHCP | Options | Router `10.0.0.1`, DNS `10.0.0.10` |

---

## Next Step

The domain is live and clients can join. Continue to [04-User-Management](../04-User-Management) to build the OU structure and bulk-provision user accounts.
