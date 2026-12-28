# Enterprise Active Directory & Wazuh SOC Home Lab

**Samman Gurung** · Gurung Technologies (simulated enterprise) · December 2026

I built a three-machine lab in VMware Workstation Pro to investigate Windows security events. I configured Active Directory and Group Policy, collected events from two Windows hosts in Wazuh, and used PowerShell to check what happened on the workstation.

[Evidence index](screenshots/) · [Investigations](#soc-investigations) · [Network diagram](#network-architecture) · [Deployment guides](#deployment-and-validation) · [PowerShell scripts](#powershell-automation) · [Troubleshooting](#troubleshooting)

## SOC investigations

| Case | What I found | Evidence |
| --- | --- | --- |
| [SOC-001 · Failed logon](investigations/SOC-001-failed-logon-analysis.md) | I reviewed Windows event 4625 on CLIENT01. Wazuh also showed a low-severity failed sign-in. The available fields do not confirm that both records describe the same attempt. | [Wazuh finding](screenshots/wazuh/03-client01-logon.png) |
| [SOC-002 · Process activity](investigations/SOC-002-process-activity-analysis.md) | I traced `HOSTNAME.EXE` from creation to exit using events 4688 and 4689. Windows recorded PID `0x554`, which matches PID `1364` in Wazuh. | [Windows records](screenshots/group-policy/) · [Wazuh results](screenshots/wazuh/04-process-events.png) |
| [SOC-003 · File integrity](investigations/SOC-003-file-integrity-monitoring.md) | I tracked a test file through creation, modification and deletion. Its size grew from 48 to 93 bytes and its SHA-256 hash changed. | [File history](screenshots/wazuh/06-file-integrity.png) |

### How I verified a file change

I monitored `C:\FIM-Test\confidential.txt` on CLIENT01. Wazuh lists the newest event first, so the sequence reads from bottom to top. The deletion record retains the modified file's size and hash. The hash change confirms a change in content. Identifying who made it would require additional evidence.

![Wazuh records for the creation, modification and deletion of confidential.txt](screenshots/wazuh/06-file-integrity.png)

## Network architecture

The lab uses the `corp.gurung.test` domain on `192.168.100.0/24`. DC01 provides domain services to CLIENT01. Both Windows hosts forward events to WAZUH01.

![Lab topology showing the domain controller, workstation and Wazuh server](architecture/network-architecture%20%281%29.png)

| Host | Operating system | Lab IP address | Role |
| --- | --- | --- | --- |
| DC01 | Windows Server 2025 | 192.168.100.10 | Active Directory Domain Services, DNS, DHCP and Wazuh agent 001 |
| CLIENT01 | Windows 11 Enterprise | 192.168.100.100 | Domain workstation and Wazuh agent 002 |
| WAZUH01 | Ubuntu Server 24.04 LTS | 192.168.100.20 | Wazuh manager, indexer and dashboard |

## Deployment and validation

| Deployment guide | What I checked | Screenshots |
| --- | --- | --- |
| [01 · Active Directory](documentation/01-active-directory-deployment.md) | Domain trust, DNS resolution, workstation OU placement and DHCP lease | [Active Directory](screenshots/active-directory/) |
| [02 · Group Policy](documentation/02-group-policy-security.md) | Applied AutoLock, Defender and Advanced Auditing policies, then verified process auditing in the Security log | [Group Policy](screenshots/group-policy/) |
| [03 · Wazuh SIEM](documentation/03-wazuh-siem-deployment.md) | Both agents were active and the dashboard displayed Windows activity from each host | [Wazuh](screenshots/wazuh/) |

## PowerShell automation

I ran these checks on CLIENT01. The event counts reflect one lab run.

| Script | Observed result |
| --- | --- |
| [Test-DomainHealth.ps1](scripts/Test-DomainHealth.ps1) | All five checks passed after connectivity was restored. |
| [Get-SecurityEvents.ps1](scripts/Get-SecurityEvents.ps1) | Reviewed 798 events, including 8 failed logons and 300 process creation events. |
| [Test-WazuhAgent.ps1](scripts/Test-WazuhAgent.ps1) | All seven agent checks passed, including manager connectivity and file monitoring configuration. |
| [Test-FileIntegrity.ps1](scripts/Test-FileIntegrity.ps1) | A separate test file matched its baseline before editing and produced a SHA-256 mismatch afterward. |

[View all four PowerShell outputs](screenshots/powershell/)

## Troubleshooting

**Domain trust.** CLIENT01 could resolve DC01, but its secure channel test returned `False`. I repaired the channel and repeated the test. It returned `True`. [Compare the initial check](screenshots/active-directory/01-dns-and-trust.png) with [the repair result](screenshots/active-directory/02-trust-repair.png).

**Wazuh connectivity.** During a later interruption, I checked the DHCP scope and renewed the workstation lease. I then reviewed the agent log, which showed that the manager became reachable again and real-time file monitoring restarted. The log confirms recovery but leaves the cause of the outage open. [View the lease](screenshots/active-directory/05-client-lease.png) · [Read the agent log](screenshots/wazuh/05-agent-recovery.png)

## Project scope

I used this controlled virtual environment to practice defensive security monitoring, incident investigation and Windows administration. The accounts and test activity belong to the simulated lab.
