# Active Directory Home Lab - Healthcare IT Environment

## Overview

This project demonstrates a fully configured **Windows Server 2022 Active Directory** environment simulating the IT infrastructure of **Serenity Springs Assisted Living**, a 150-bed assisted living facility. The lab showcases core enterprise administration skills including domain services, Group Policy management, user provisioning, and security hardening -- all built from scratch in a virtualized environment.

The environment mirrors real-world healthcare IT operations with department-based Organizational Units, role-based access control, and security policies aligned with HIPAA-adjacent best practices.

---

## Table of Contents

| Section | Description |
|---------|-------------|
| [01-Planning](./01-Planning) | Network topology, IP scheme, naming conventions, and OU design |
| [02-Environment-Setup](./02-Environment-Setup) | VirtualBox/Hyper-V configuration, OS installation, and network setup |
| [03-AD-Configuration](./03-AD-Configuration) | AD DS, DNS, and DHCP role installation and domain promotion |
| [04-User-Management](./04-User-Management) | OU structure, bulk user creation, and group membership |
| [05-Security-Policies](./05-Security-Policies) | Group Policy Objects, password policies, and audit configuration |
| [06-Troubleshooting](./06-Troubleshooting) | Common issues encountered and their resolutions |
| [screenshots](./screenshots) | Visual documentation of key configuration steps |

---

## Lab Architecture

```
 +======================================================================+
 |                        VIRTUALBOX HOST MACHINE                       |
 |                        (Windows 11 / 16 GB RAM)                      |
 +======================================================================+
        |                                              |
        | NAT Network: 10.0.0.0/24                     |
        | (Internal + Internet Access)                  |
        |                                              |
 +------+-------------------------------+   +----------+--------------+
 |  WINDOWS SERVER 2022 (DC01)          |   |  WINDOWS 11 (CLIENT01)  |
 |  ----------------------------------- |   |  ---------------------- |
 |  Hostname : DC01                     |   |  Hostname : CLIENT01   |
 |  IP       : 10.0.0.10/24            |   |  IP       : DHCP       |
 |  Domain   : serenitysprings.local    |   |  DNS      : 10.0.0.10  |
 |                                      |   |                        |
 |  Roles:                              |   |  Status:               |
 |    - AD Domain Services              |   |    - Domain-joined     |
 |    - DNS Server                      |   |    - GP applied        |
 |    - DHCP Server                     |   |    - Test workstation  |
 |      Scope: 10.0.0.100 - 10.0.0.200 |   |                        |
 +--------------------------------------+   +------------------------+
        |                                              |
        +-------------------- LAN ---------------------+
```

---

## Organizational Unit Structure

```
serenitysprings.local
 +-- Serenity Springs
      +-- Nursing
      |    +-- Users
      |    +-- Computers
      +-- Administration
      |    +-- Users
      |    +-- Computers
      +-- IT
      |    +-- Users
      |    +-- Computers
      +-- Physicians
      |    +-- Users
      |    +-- Computers
      +-- Dietary
           +-- Users
           +-- Computers
```

---

## Skills Demonstrated

- **Windows Server Administration** -- Installed and configured Windows Server 2022 as a domain controller
- **Active Directory Domain Services** -- Promoted server to DC, created and managed a custom domain
- **DNS & DHCP** -- Configured forward/reverse lookup zones and DHCP scopes for automated IP assignment
- **Organizational Unit Design** -- Structured OUs by department reflecting real healthcare facility operations
- **User & Group Management** -- Bulk-created user accounts with PowerShell; assigned security group memberships
- **Group Policy Management** -- Authored and linked GPOs for password policies, drive mappings, and desktop lockdown
- **Security Hardening** -- Implemented account lockout policies, audit logging, and restricted local admin access
- **Client Management** -- Joined Windows 11 workstation to the domain and validated policy application
- **Troubleshooting & Documentation** -- Diagnosed DNS resolution, domain join, and replication issues with systematic approaches

---

## Tools Used

| Tool | Purpose |
|------|---------|
| VirtualBox / Hyper-V | Virtualization platform |
| Windows Server 2022 | Domain controller OS |
| Windows 11 Pro | Client workstation OS |
| Active Directory Users and Computers (ADUC) | OU and user management |
| Group Policy Management Console (GPMC) | GPO creation and linking |
| DNS Manager | DNS zone configuration |
| DHCP Manager | IP address scope management |
| PowerShell | Automation and bulk operations |
| Server Manager | Role installation and dashboard |

---

## Getting Started

1. **Review the plan** -- Start with [01-Planning](./01-Planning) for the full network design and IP scheme
2. **Build the environment** -- Follow [02-Environment-Setup](./02-Environment-Setup) to create the VMs
3. **Configure AD** -- Walk through [03-AD-Configuration](./03-AD-Configuration) for domain services setup
4. **Provision users** -- See [04-User-Management](./04-User-Management) for OU creation and bulk user scripts
5. **Apply policies** -- Implement GPOs from [05-Security-Policies](./05-Security-Policies)
6. **Review troubleshooting** -- Reference [06-Troubleshooting](./06-Troubleshooting) for common issues

---

## License

This project is licensed under the MIT License. See [LICENSE](./LICENSE) for details.
