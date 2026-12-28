# Enterprise Active Directory & Wazuh SOC Home Lab

**Author:** Samman Gurung  
**Organization:** Gurung Technologies (Simulated Enterprise)  
**Project Type:** Cybersecurity Home Lab | Blue Team | SOC Monitoring

## Project Overview

I designed and implemented a virtual enterprise environment
to develop practical skills in Active Directory administration,
endpoint security, centralized logging, security monitoring,
and incident investigation.

The environment simulates a corporate network using VMware
Workstation Pro, Windows Server 2025, Windows 11 Enterprise,
and Wazuh SIEM.

## Network Architecture

![Enterprise Network Architecture](architecture/network-architecture%20%281%29.png)

[View Architecture Documentation](architecture/README.md)

## Lab Infrastructure

| Hostname | Operating System | IP Address | Role |
|----------|------------------|------------|------|
| DC01 | Windows Server 2025 | 192.168.100.10 | Active Directory, DNS, DHCP |
| CLIENT01 | Windows 11 Enterprise | 192.168.100.100 | Domain Workstation |
| WAZUH01 | Ubuntu Server 24.04 LTS | 192.168.100.20 | Wazuh SIEM |

## Technologies Used

- VMware Workstation Pro
- Windows Server 2025
- Windows 11 Enterprise
- Linux
- Active Directory Domain Services
- Group Policy Management
- DNS and DHCP
- Wazuh SIEM
- PowerShell
- Windows Event Viewer

## Security Implementations

- Active Directory domain configuration
- Organizational Unit management
- Group Policy deployment
- Workstation automatic lock policy
- Microsoft Defender policy deployment
- Advanced Windows security auditing
- Centralized security event collection
- Real-time file integrity monitoring

## Security Monitoring and Investigations

| Investigation | Evidence |
|---------------|----------|
| Failed Logon Analysis | Windows Event ID 4625 |
| Process Creation | Windows Event ID 4688 |
| Process Termination | Windows Event ID 4689 |
| File Creation | Wazuh FIM |
| File Modification | SHA-256 hash comparison |
| File Deletion | Wazuh FIM |

## Troubleshooting Experience

- Repaired a broken Active Directory secure channel.
- Restored Group Policy processing.
- Diagnosed DHCP connectivity issues.
- Restored Wazuh agent communication.
- Verified security event ingestion.

## Skills Demonstrated

- Windows Server Administration
- Active Directory Administration
- Network Troubleshooting
- Endpoint Security
- SIEM Administration
- Security Log Analysis
- File Integrity Monitoring
- PowerShell Scripting
- Technical Documentation

## Project Objective

Develop hands-on experience relevant to SOC Analyst,
Cybersecurity Analyst, IT Support, and Systems Administrator
positions through practical enterprise security scenarios.

## Disclaimer

This project was conducted in a controlled virtual lab
environment for educational and defensive cybersecurity
purposes.
