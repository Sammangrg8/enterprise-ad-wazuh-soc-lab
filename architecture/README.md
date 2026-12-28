# Network Architecture

This directory contains the network architecture and
infrastructure documentation for the Gurung Technologies
Enterprise Cybersecurity Home Lab.

![Domain services and event flow to WAZUH01](network-architecture%20%281%29.png)

[Project overview](../README.md) · [Agent inventory](../screenshots/wazuh/01-active-agents.png)

## Infrastructure

| Hostname | Operating System | Role |
|----------|------------------|------|
| DC01 | Windows Server 2025 | Active Directory, DNS, DHCP |
| CLIENT01 | Windows 11 Enterprise | Domain Workstation |
| WAZUH01 | Ubuntu Server 24.04 LTS | Wazuh SIEM and Security Monitoring |

## Network Configuration

- Virtualization: VMware Workstation Pro
- Domain: corp.gurung.test
- Internal Network: 192.168.100.0/24
- Security Monitoring: Wazuh
