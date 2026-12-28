# Lab evidence

[Project overview](../README.md) · [Network diagram](../architecture/README.md)

## Validation by system

| Evidence | What the captures show |
| --- | --- |
| [Active Directory](active-directory/) | DNS resolution, trust repair, workstation OU, DHCP scope and renewed lease |
| [Group Policy](group-policy/) | Three applied workstation policies, effective audit settings and process records |
| [Wazuh](wazuh/) | Two active agents, Windows findings, process records, agent recovery and file changes |
| [PowerShell](powershell/) | Five domain checks and seven agent checks passed. One run reviewed 798 events. A separate file test detected a hash mismatch. |

## Investigations

| Report | Selected evidence |
| --- | --- |
| [SOC-001 · Failed logon](../investigations/SOC-001-failed-logon-analysis.md) | [CLIENT01 failed sign-in finding](wazuh/03-client01-logon.png) |
| [SOC-002 · Process activity](../investigations/SOC-002-process-activity-analysis.md) | [Creation](group-policy/04-process-creation.png) · [Exit](group-policy/06-process-exit.png) · [Wazuh records](wazuh/04-process-events.png) |
| [SOC-003 · File integrity](../investigations/SOC-003-file-integrity-monitoring.md) | [File size, actions and SHA-256 values](wazuh/06-file-integrity.png) |

These excerpts come from a controlled lab. Each folder explains what the captures establish and where further validation would be needed.
