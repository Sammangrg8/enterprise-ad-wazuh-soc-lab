# PowerShell validation on CLIENT01

I tested four PowerShell scripts on a Windows 11 domain workstation on December 27, 2026. Each section links to the corresponding script. The screenshots are cropped excerpts of the original terminal output.

## 1. Domain health

[View Test-DomainHealth.ps1](../../scripts/Test-DomainHealth.ps1)

All five checks passed after I restored connectivity to DC01. CLIENT01 resolved the domain controller, received an ICMP reply, and verified its secure channel. Domain membership and Netlogon also passed.

![Five domain health checks passed](01-domain-health-check.png)

## 2. Security events

[View Get-SecurityEvents.ps1](../../scripts/Get-SecurityEvents.ps1)

The script reviewed 798 events, including 8 failed logons and 300 process creation events. The screenshot shows the process list and summary. I cropped out individual failed logon records to keep account names private.

![Process activity and security event counts](02-security-event-analysis.png)

## 3. Wazuh agent health

[View Test-WazuhAgent.ps1](../../scripts/Test-WazuhAgent.ps1)

All seven checks passed. The agent reported a connection to the manager, and the local configuration included real-time monitoring for the test directory. To check event collection in Wazuh Discover, I used a [separate file monitoring test](../../investigations/SOC-003-file-integrity-monitoring.md).

![Seven Wazuh agent checks passed](03-wazuh-agent-health-check.png)

## 4. File integrity

[View Test-FileIntegrity.ps1](../../scripts/Test-FileIntegrity.ps1)

The original file matched its SHA-256 baseline. After I appended a test line to `integrity-test.txt`, the script reported a mismatch against the same baseline. Both outcomes were expected.

![Verified baseline followed by a detected modification](04-file-integrity-verification.png)

[Evidence index](../README.md) · [Project overview](../../README.md)
