# 03 — Wazuh SIEM Deployment and Agent Integration

## Objective

Deploy a centralized Security Information and Event
Management (SIEM) platform to collect, analyze, and
monitor security events across a simulated enterprise
Active Directory environment.

## 1. SIEM Infrastructure

| Component | Configuration |
|-----------|---------------|
| Server Hostname | WAZUH01 |
| Operating System | Ubuntu Server 24.04 LTS |
| SIEM Platform | Wazuh 5.0 |
| Internal IP Address | 192.168.100.20 |
| Internal Interface | ens34 |
| Secondary Interface | ens33 |
| Network | 192.168.100.0/24 |
| Agent Communication | HTTPS over TCP 1517 |
| Virtualization | VMware Workstation Pro |

## 2. Wazuh Architecture

I deployed the Wazuh environment using three central
components.

| Component | Function |
|-----------|----------|
| Wazuh Manager | Receives and processes endpoint security events |
| Wazuh Indexer | Stores and indexes security data |
| Wazuh Dashboard | Provides security visualization and investigation capabilities |

The centralized monitoring server collects security
telemetry from Windows systems within the lab.

[View Network Architecture](../architecture/README.md) · [Review agent and event evidence](../screenshots/wazuh/)

## 3. Windows Agent Integration

I integrated Windows endpoints into the centralized
Wazuh monitoring environment.

| Agent ID | Hostname | Operating System | Role |
|----------|----------|------------------|------|
| 001 | DC01 | Windows Server 2025 | Domain Controller |
| 002 | CLIENT01 | Windows 11 Enterprise | Workstation |

### Monitoring Objectives

- Centralize Windows Security event logs.
- Monitor authentication activity.
- Track process creation and termination.
- Detect file integrity changes.
- Support security investigations.

## 4. Wazuh Manager Validation

I verified the Wazuh Manager service and network
configuration on the Ubuntu server.

### Check Network Interfaces

```bash
ip -br addr
```

### Verify Manager Service

```bash
sudo systemctl status wazuh-manager --no-pager
```

### Verify Agent Communication Port

```bash
sudo ss -lntp | grep 1517
```

### Observed Results

| Validation | Result |
|------------|--------|
| Wazuh Manager | Active and running |
| Internal Network Interface | UP |
| Internal IP Address | 192.168.100.20 |
| TCP Port 1517 | Listening |

## 5. Windows Agent Validation

I verified the Wazuh agent service and manager
connectivity on CLIENT01.

### Check Agent Service

```powershell
Get-Service WazuhSvc
```

### Test Manager Connectivity

```powershell
Test-NetConnection 192.168.100.20 -Port 1517
```

### Verify Agent Connection State

```powershell
Select-String -Path `
"C:\Program Files (x86)\ossec-agent\wazuh-agent.state" `
-Pattern "^status"
```

### Review Agent Logs

```powershell
Get-Content `
"C:\Program Files (x86)\ossec-agent\ossec.log" `
-Tail 30
```

### Verified Results

| Validation | Result |
|------------|--------|
| Wazuh Agent Service | Running |
| TCP Connectivity | Successful |
| Agent Connection State | Connected |
| Event Collection | Verified |

## 6. Troubleshooting Agent Connectivity

### Incident Description

During File Integrity Monitoring configuration,
the Windows agent reported that the Wazuh Manager
was unreachable.

The agent service was running, but security event
production had been paused.

### Observed Error Messages

```text
Manager unreachable. Pausing module event production.

Process locked due to agent is offline.
Waiting for connection.
```

### Investigation

I performed network and service diagnostics on
CLIENT01, DC01, and WAZUH01.

#### CLIENT01

```powershell
ping 192.168.100.20
Test-NetConnection 192.168.100.20 -Port 1517
Get-NetIPConfiguration
```

#### DC01

```powershell
Get-Service DHCPServer
Get-DhcpServerv4Scope
```

#### WAZUH01

```bash
ip -br addr
sudo systemctl status wazuh-manager --no-pager
sudo ss -lntp | grep 1517
```

### Findings

CLIENT01 had assigned itself an Automatic Private
IP Addressing (APIPA) address.

| Property | Observed Value |
|----------|----------------|
| Incorrect IPv4 Address | 169.254.100.120 |
| Expected Network | 192.168.100.0/24 |
| Manager Connectivity | Failed |
| DHCP Server Service | Running |
| DHCP Scope | Active |
| Wazuh Manager | Running |

The workstation lacked a valid DHCP lease on the
enterprise network, preventing communication with
the Wazuh Manager.

### Resolution

I renewed the workstation's DHCP lease.

```powershell
ipconfig /renew Ethernet0
```

I then verified the updated network configuration.

```powershell
Get-NetIPConfiguration
Test-NetConnection 192.168.100.20 -Port 1517
```

### Recovery Results

| Property | Result |
|----------|--------|
| Workstation IP | 192.168.100.100 |
| DNS Server | 192.168.100.10 |
| Domain Network | corp.gurung.test |
| TCP Connectivity | Successful |
| Agent Status | Connected |

The agent logs confirmed recovery and resumed
security event production.

```text
Manager reachable again. Resuming module event production.

Real-time file integrity monitoring started.
```

## 7. Security Event Collection

I used Wazuh Discover to investigate Windows
security telemetry.

### Data Source

```text
wazuh-events-v5*
```

### Process Creation and Termination

```text
wazuh.agent.name: "CLIENT01" AND (event.code: "4688" OR event.code: "4689")
```

### Specific Process Investigation

```text
wazuh.agent.name: "CLIENT01" AND process.name: "HOSTNAME.EXE"
```

### File Integrity Monitoring

```text
wazuh.agent.name: "CLIENT01" AND file.path: *confidential.txt
```

## 8. Event Collection Results

| Security Event | Result |
|----------------|--------|
| Process Creation — 4688 | Verified |
| Process Termination — 4689 | [Windows event verified](../screenshots/group-policy/05-event-query.png). The [dashboard excerpt](../screenshots/wazuh/04-process-events.png) partly obscures the second event code. |
| File Creation | Verified |
| File Modification | Verified |
| File Deletion | Verified |
| SHA-256 Hash Collection | Verified |

I confirmed that Windows security events and file
integrity changes were searchable in Wazuh Discover.

I also observed that process events were available
in Discover even when the Threat Hunting Findings
view returned no matching results.

This demonstrated the importance of distinguishing
collected security events from generated findings
during an investigation.

## 9. Skills Demonstrated

- SIEM Deployment and Administration
- Linux Server Administration
- Windows Agent Integration
- Centralized Log Management
- Security Event Investigation
- Network Connectivity Troubleshooting
- DHCP Troubleshooting
- File Integrity Monitoring
- Dashboard Query Language (DQL)
- PowerShell Administration

## 10. Lessons Learned

This deployment demonstrated the relationship between
network availability, endpoint connectivity, and
centralized security monitoring.

A running endpoint security service alone does not
guarantee successful event collection.

I learned to validate the complete monitoring
process, including network connectivity, agent
connection state, manager availability, and indexed
security events.

---

[Previous — Group Policy and Workstation Security](02-group-policy-security.md)

[Back to Project Overview](../README.md)
