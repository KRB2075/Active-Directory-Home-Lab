# 02 - Environment Setup

This section covers building the virtual infrastructure: the VirtualBox NAT network, the Windows Server 2022 VM (DC01), and the Windows 11 client VM (CLIENT01). At the end of this stage both VMs boot, the server has a static IP, and the two machines can ping each other.

> Hyper-V works equally well. Where steps differ, the Hyper-V equivalent is noted.

---

## Host Requirements

| Resource | Minimum | Used in this lab |
|----------|---------|------------------|
| Host RAM | 8 GB | 16 GB |
| Free disk | 80 GB | 120 GB |
| CPU | 4 cores w/ virtualization (VT-x/AMD-V) | 8 cores |
| Virtualization | VirtualBox 7.x or Hyper-V | VirtualBox 7.0 |

**ISOs needed**

- Windows Server 2022 Evaluation (180-day) — Microsoft Evaluation Center
- Windows 11 Pro (Media Creation Tool or Evaluation)

---

## Step 1 — Create the NAT Network

A NAT Network (not the default "NAT" adapter) lets the VMs talk to *each other* and reach the internet.

**VirtualBox → File → Tools → Network Manager → NAT Networks → Create**

| Setting | Value |
|---------|-------|
| Name | `LabNet` |
| IPv4 Prefix | `10.0.0.0/24` |
| DHCP | **Disabled** (our DC provides DHCP, not VirtualBox) |
| Supports IPv6 | Off |

> Disabling VirtualBox's built-in DHCP is critical — otherwise two DHCP servers fight over the subnet and clients get the wrong DNS.

*Hyper-V equivalent:* create an **Internal** virtual switch, then a NAT via `New-NetNat`.

---

## Step 2 — Create the Server VM (DC01)

**New VM**

| Setting | Value |
|---------|-------|
| Name | `DC01` |
| Type / Version | Microsoft Windows / Windows 2022 (64-bit) |
| RAM | 4096 MB |
| CPUs | 2 |
| Disk | 60 GB (dynamically allocated) |
| Network adapter | Attached to **NAT Network → LabNet** |

Mount the Server 2022 ISO and install:

1. Choose **Windows Server 2022 Standard (Desktop Experience)** — the GUI version, easier for a lab.
2. Custom install → the 60 GB disk.
3. Set the local Administrator password.
4. Install VirtualBox **Guest Additions** (Devices → Insert Guest Additions CD) for clipboard and better display.

---

## Step 3 — Configure the Server's Static IP

Open **PowerShell as Administrator** on DC01:

```powershell
# Identify the adapter name (usually "Ethernet")
Get-NetAdapter

# Set static IP, mask (/24 = prefix 24), and gateway
New-NetIPAddress -InterfaceAlias "Ethernet" `
  -IPAddress 10.0.0.10 -PrefixLength 24 -DefaultGateway 10.0.0.1

# Point DNS at itself (it will become the domain DNS server)
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 127.0.0.1
```

Verify:

```powershell
Get-NetIPConfiguration
Test-NetConnection 8.8.8.8   # confirms internet via NAT
```

---

## Step 4 — Rename the Server

```powershell
Rename-Computer -NewName "DC01" -Restart
```

After reboot, confirm with `hostname`.

---

## Step 5 — Create the Client VM (CLIENT01)

**New VM**

| Setting | Value |
|---------|-------|
| Name | `CLIENT01` |
| Type / Version | Microsoft Windows / Windows 11 (64-bit) |
| RAM | 4096 MB |
| CPUs | 2 |
| Disk | 50 GB (dynamically allocated) |
| Network adapter | NAT Network → **LabNet** |
| Misc | Enable EFI + a virtual TPM if prompted (Win 11 requirement) |

Install Windows 11 Pro, create a local account for now (it joins the domain in section 04), and install Guest Additions.

Leave CLIENT01's network on **automatic (DHCP)** — it will pull its address and DNS from DC01 once DHCP is configured.

---

## Step 6 — Connectivity Check

At this point DHCP isn't running yet, so temporarily set CLIENT01 to a static address in the same subnet just to test reachability, **or** simply confirm DC01 reaches the internet. Once DHCP is live (section 03), CLIENT01 will get `10.0.0.100+` automatically.

Quick test from DC01:

```powershell
Test-NetConnection 10.0.0.1   # gateway reachable
```

---

## Snapshots

Before promoting the server to a domain controller, take a VirtualBox **snapshot** of DC01 named `Pre-Promotion`. If anything goes wrong during `dcpromo`, you can roll back in seconds instead of reinstalling.

**Machine → Take Snapshot → `Pre-Promotion`**

---

## Next Step

The base machines are ready. Continue to [03-AD-Configuration](../03-AD-Configuration) to install the AD DS, DNS, and DHCP roles and promote DC01 to a domain controller.
