# 01 — Active Directory Deployment

[View DNS, trust repair and DHCP evidence](../screenshots/active-directory/)

## Objective

Deploy a centralized Active Directory environment to manage
domain authentication, workstation configurations, DNS,
DHCP, and security policies within a simulated enterprise.

## Environment

| Component | Configuration |
|----------|---------------|
| Hypervisor | VMware Workstation Pro |
| Server | Windows Server 2025 |
| Domain Controller | DC01 |
| Domain Name | corp.gurung.test |
| NetBIOS Name | CORP |
| Server IP | 192.168.100.10 |
| Subnet Mask | 255.255.255.0 |
| DNS Server | 192.168.100.10 |
| Client | Windows 11 Enterprise |
| Client Hostname | CLIENT01 |

## 1. Domain Controller Deployment

I deployed Windows Server 2025 as a virtual machine and
configured it as the domain controller for the simulated
Gurung Technologies environment.

The deployment included:

- Configuring the server hostname as DC01.
- Assigning a static IPv4 address.
- Installing Active Directory Domain Services.
- Promoting the server to a domain controller.
- Creating the corp.gurung.test domain.
- Configuring DNS and DHCP services.

## 2. DHCP Configuration

I configured a DHCP scope to automatically distribute
IPv4 addresses to client workstations.

| Setting | Value |
|---------|-------|
| Network | 192.168.100.0/24 |
| Start Address | 192.168.100.100 |
| End Address | 192.168.100.200 |
| Lease Duration | 8 days |
| DNS Server | 192.168.100.10 |
| Scope Status | Active |

### Validation Commands

```powershell
Get-Service DHCPServer
Get-DhcpServerv4Scope
```

The DHCP service was running and the configured scope
was active.

## 3. Organizational Unit Management

I organized the workstation computer account within
Active Directory to support targeted Group Policy deployment.

| Object | Name |
|--------|------|
| Domain | corp.gurung.test |
| Parent OU | Gurung Technologies |
| Child OU | Workstations |
| Computer Account | CLIENT01 |

## 4. Domain Workstation Integration

I joined the Windows 11 Enterprise workstation to the
corp.gurung.test domain.

The workstation received its network configuration
through DHCP and used DC01 for DNS resolution.

### Validation Commands

```powershell
Get-NetIPConfiguration
Resolve-DnsName DC01.corp.gurung.test
nltest /dsgetdc:corp.gurung.test /force
Test-ComputerSecureChannel -Verbose
```

## 5. Troubleshooting a Broken Domain Trust

### Issue

During Group Policy validation, the computer policy
update stopped progressing.

### Investigation

I performed the following diagnostic checks:

- Verified network connectivity to DC01.
- Confirmed DNS name resolution.
- Verified the Netlogon service was running.
- Confirmed domain controller discovery.
- Checked time synchronization.
- Tested the workstation's secure channel.

```powershell
Test-ComputerSecureChannel -Verbose
```

The command returned False, confirming that the secure
channel between CLIENT01 and the domain was broken.

### Resolution

I repaired the secure channel using authorized
domain credentials.

```powershell
Test-ComputerSecureChannel -Repair `
-Server DC01.corp.gurung.test `
-Credential (Get-Credential) -Verbose
```

### Verification

```powershell
Test-ComputerSecureChannel -Verbose
gpupdate /target:computer /force
gpresult /scope computer /r
```

The secure channel returned True, and the computer
Group Policy update completed successfully.

## 6. Validation Results

| Validation | Result |
|------------|--------|
| Domain Controller Discovery | Passed |
| DNS Resolution | Passed |
| DHCP Address Assignment | Passed |
| Netlogon Service | Running |
| Domain Secure Channel | Repaired |
| Group Policy Processing | Passed |
| Workstation Domain Membership | Confirmed |

## Skills Demonstrated

- Active Directory Domain Services
- Windows Server Administration
- DNS and DHCP Management
- Organizational Unit Management
- Domain Trust Troubleshooting
- PowerShell Administration
- Group Policy Validation

## Lessons Learned

This deployment strengthened my understanding of how
Active Directory, DNS, DHCP, time synchronization, and
domain trust relationships interact.

Troubleshooting the broken secure channel demonstrated
the importance of validating individual infrastructure
services before making configuration changes.

---

[Back to Project Overview](../README.md)
