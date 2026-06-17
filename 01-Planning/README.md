# 01 - Planning

Before building anything, I designed the environment on paper. Good AD deployments fail or succeed at the planning stage — naming, addressing, and OU structure are painful to change once users and policies depend on them.

This section documents the network design, IP addressing scheme, naming conventions, and Organizational Unit (OU) strategy for the **Serenity Springs Assisted Living** domain (`serenitysprings.local`).

---

## Design Goals

1. **Realism** — Mirror how a small healthcare facility (≈150 beds, ≈60 staff accounts) would actually be structured.
2. **Least privilege** — Department-based OUs so Group Policy and delegation can be scoped tightly.
3. **Repeatability** — Everything documented well enough to rebuild from scratch.
4. **Security baseline** — HIPAA-adjacent controls (account lockout, audit logging, restricted local admin) built in from day one, not retrofitted.

---

## Network Topology

A single virtual subnet on a VirtualBox **NAT Network** provides both internal connectivity (DC ↔ client) and outbound internet (Windows Updates, role downloads).

```
                 Internet
                    |
        +-----------------------+
        |   VirtualBox NAT Net   |   10.0.0.0/24
        +-----------------------+
            |                 |
     10.0.0.10 (static)     DHCP (.100-.200)
   +----------------+      +------------------+
   |  DC01          |      |  CLIENT01        |
   |  Server 2022   |      |  Windows 11 Pro  |
   |  ADDS/DNS/DHCP |      |  Domain-joined   |
   +----------------+      +------------------+
```

---

## IP Addressing Scheme

| Host | Role | IP Address | Assignment | DNS |
|------|------|-----------|------------|-----|
| DC01 | Domain Controller / DNS / DHCP | `10.0.0.10` | Static | `127.0.0.1` (self) |
| CLIENT01 | Test workstation | `10.0.0.100`–`10.0.0.200` | DHCP | `10.0.0.10` |
| (reserved) | Future servers / network gear | `10.0.0.2`–`10.0.0.9` | Static | `10.0.0.10` |
| (reserved) | Static infrastructure | `10.0.0.11`–`10.0.0.99` | Static | `10.0.0.10` |

**Key decisions**

- The DC uses a **static IP**. A domain controller that gets its address from DHCP is a recipe for DNS and authentication failures.
- The DC points its own DNS to **itself** (`127.0.0.1`) because it *is* the DNS server for the domain.
- The DHCP scope (`.100`–`.200`) is deliberately separated from the static range so infrastructure addresses never collide with leased client addresses.
- Default gateway is the NAT network gateway (`10.0.0.1`), provided automatically by VirtualBox.

---

## Naming Conventions

| Object Type | Convention | Example |
|-------------|-----------|---------|
| Domain (internal) | `<org>.local` | `serenitysprings.local` |
| Domain Controller | `DC` + number | `DC01` |
| Client workstation | `CLIENT` / `WS` + number | `CLIENT01` |
| User account (UPN) | `firstinitial` + `lastname` | `jsmith` → `jsmith@serenitysprings.local` |
| Security group | `SG-` + `Department` | `SG-Nursing` |
| GPO | `Function` + `– Scope` | `Password Policy – Domain` |

> **Why `.local`?** This is an isolated lab with no public DNS. In production I would use a registered subdomain (e.g. `ad.serenitysprings.com`) to avoid split-DNS headaches, but `.local` is standard and safe for a self-contained lab.

---

## Organizational Unit (OU) Design

OUs are organized **by department**, with separate child OUs for **Users** and **Computers**. This is the structure that makes role-based Group Policy and administrative delegation clean.

```
serenitysprings.local
└── Serenity Springs            <- top-level container for all managed objects
    ├── Nursing
    │   ├── Users
    │   └── Computers
    ├── Administration
    │   ├── Users
    │   └── Computers
    ├── IT
    │   ├── Users
    │   └── Computers
    ├── Physicians
    │   ├── Users
    │   └── Computers
    └── Dietary
        ├── Users
        └── Computers
```

**Why this layout**

- A single top-level `Serenity Springs` OU keeps all managed objects out of the default `Users`/`Computers` containers (which can't have GPOs linked to them directly).
- Splitting `Users` and `Computers` inside each department lets me apply *user* policies (drive maps, desktop settings) and *computer* policies (security baselines, lockdown) independently.
- Department granularity supports least privilege: e.g., `SG-IT` can be delegated rights only within the IT OU; Nursing staff get a locked-down desktop while IT staff don't.

---

## Security Group Plan

| Group | Type | Members | Purpose |
|-------|------|---------|---------|
| `SG-Nursing` | Global / Security | Nursing staff | Shared folder access, nursing GPO targeting |
| `SG-Administration` | Global / Security | Front office / billing | Admin share access |
| `SG-IT` | Global / Security | IT staff | Delegated admin, workstation local admin |
| `SG-Physicians` | Global / Security | Providers | Clinical share access |
| `SG-Dietary` | Global / Security | Kitchen / dietary | Dietary share access |

Group-based access (not per-user permissions) is a core principle — add a user to a group, they inherit access; remove them, it's gone. No orphaned permissions.

---

## Next Step

With the design locked, the build starts in [02-Environment-Setup](../02-Environment-Setup) — creating the VMs and network.
