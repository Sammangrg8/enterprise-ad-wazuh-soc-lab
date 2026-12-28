# Wazuh SIEM evidence

On December 27, 2026, I verified that Wazuh displayed Windows activity from both lab hosts. I also matched a process on CLIENT01 to its Windows Security log and traced a test file through creation, modification and deletion.

[Wazuh deployment](../../documentation/03-wazuh-siem-deployment.md) · [Evidence index](../README.md)

## 1. Agent status

The dashboard showed both Windows agents as **active** at the time of capture. DC01 used agent 001 and CLIENT01 used agent 002. Both reported version 5.0.0.

![Wazuh agent inventory showing DC01 and CLIENT01 active](01-active-agents.png)

## 2. Domain controller findings

I checked for records from DC01 to confirm that the dashboard was receiving Windows activity. The visible rows show medium-level findings about special privileges. The titles are truncated, so these rows alone cannot establish whether the activity was unusual.

![DC01 Windows system activity findings](02-dc01-findings.png)

## 3. Failed logon on CLIENT01

Wazuh displayed a low-level finding for a failed logon with the test username `NoSuchLabUser927`. The agent name ties the finding to CLIENT01. The surrounding informational rows are separate events.

![Failed logon finding for NoSuchLabUser927 on CLIENT01](03-client01-logon.png)

[Read the failed logon investigation](../../investigations/SOC-001-failed-logon-analysis.md)

## 4. Process activity across two sources

Wazuh returned two rows for `HOSTNAME.EXE` on CLIENT01. Both show PID **1364**, matching **0x554** in the Windows Security log. The executable path also matches.

![Two Wazuh process records with PID 1364 and visible event 4688](04-process-events.png)

The dashboard shows event 4688 in the lower row. A tooltip covers part of the upper event code. The [Windows event header](../group-policy/05-event-query.png) shows event 4689, and the [exit details](../group-policy/06-process-exit.png) show the matching PID and path. The two sources display different clock times, so I used the host, path and PID to compare this test.

[Read the process investigation](../../investigations/SOC-002-process-activity-analysis.md)

## 5. Agent communication recovery

The CLIENT01 log shows failed connections to `192.168.100.20` on port `1517`. At 16:25:15 the agent reported that the manager was reachable again and resumed event production. At 16:25:31 real-time file integrity monitoring started. The service check also showed WazuhSvc running.

![Agent state, connectivity warnings, recovery messages and service status](05-agent-recovery.png)

The log establishes recovery. It does not identify the cause of the interruption or confirm delivery of every event during the outage.

## 6. File integrity monitoring

I followed `C:\FIM-Test\confidential.txt` on CLIENT01. The table lists events in chronological order using dashboard times. The screenshot shows the newest event first.

| Time | Action | Recorded size | SHA-256 observation |
| --- | --- | ---: | --- |
| 17:36:48 | Created | 48 bytes | Initial hash begins with `cf11ae2b` |
| 17:41:28 | Modified | 93 bytes | New hash begins with `d48b734c` |
| 17:51:10 | Deleted | 93 bytes | Deletion record shows the last observed hash |

![Wazuh file events with action, path, size and SHA-256 values](06-file-integrity.png)

The changed hash confirms that the file contents changed. The deletion record preserves the last observed size and hash.

[Read the file integrity investigation](../../investigations/SOC-003-file-integrity-monitoring.md)
