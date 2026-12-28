# SOC-002 — Process Creation and Termination Investigation

## Case Information

| Field | Details |
|-------|---------|
| Case ID | SOC-002 |
| Analyst | Samman Gurung |
| Investigation Date | December 27, 2026 |
| Organization | Gurung Technologies |
| Environment | Controlled Cybersecurity Lab |
| Endpoint | CLIENT01 |
| Operating System | Windows 11 Enterprise |
| SIEM Platform | Wazuh 5.0 |
| Event IDs | 4688 and 4689 |
| Category | Process Activity Monitoring |
| Severity | Informational |
| Classification | Authorized Test Activity |
| Status | Closed |

## 1. Executive Summary

I conducted a controlled process activity investigation
to validate Windows advanced auditing and centralized
security event collection through Wazuh SIEM.

The investigation involved executing a standard Windows
utility, reviewing locally generated security events,
and correlating those events with records collected
by Wazuh.

Both process creation and termination events were
successfully identified in the Windows Security log
and Wazuh Discover.

## 2. Investigation Objectives

- Validate Windows process auditing.
- Identify process creation and termination events.
- Identify the parent process.
- Correlate process identifiers across data sources.
- Verify centralized security event collection.
- Analyze the process execution outcome.

## 3. Tools and Technologies

- Windows 11 Enterprise
- Windows PowerShell
- Windows Security Event Logs
- Advanced Audit Policy
- Active Directory Group Policy
- Wazuh SIEM
- Wazuh Discover

## 4. Audit Policy Validation

Before generating test activity, I verified the
effective audit configuration on CLIENT01.

### Process Creation Auditing

```powershell
auditpol /get /subcategory:"Process Creation"
```

### Process Termination Auditing

```powershell
auditpol /get /subcategory:"Process Termination"
```

### Observed Results

| Audit Subcategory | Setting |
|-------------------|---------|
| Process Creation | Success |
| Process Termination | Success |

Both audit subcategories were enabled for successful
process activity.

## 5. Controlled Test Execution

I executed the Windows hostname utility through
PowerShell to generate a controlled process activity
sample.

```powershell
hostname.exe
```

### Command Output

```text
CLIENT01
```

The command returned the workstation hostname and
generated process creation and termination events.

## 6. Windows Security Log Investigation

I queried the Windows Security event log using
PowerShell to isolate events associated with
the hostname utility.

```powershell
Get-WinEvent -FilterHashtable @{
    LogName = 'Security'
    ID = 4688,4689
    StartTime = (Get-Date).AddMinutes(-5)
} | Where-Object {
    $_.Message -like '*hostname.exe*'
} | Format-List TimeCreated,Id,Message
```

### Event ID 4688 — Process Creation

| Evidence Field | Observed Value |
|----------------|----------------|
| Event ID | 4688 |
| New Process Name | HOSTNAME.EXE |
| Executable Path | `C:\Windows\System32\HOSTNAME.EXE` |
| New Process ID | 0x554 |
| Creator Process ID | 0x14cc |
| Parent Process | powershell.exe |
| Logon ID | 0x628FA |
| Command Line | Empty |

### Event ID 4689 — Process Termination

| Evidence Field | Observed Value |
|----------------|----------------|
| Event ID | 4689 |
| Process Name | HOSTNAME.EXE |
| Process ID | 0x554 |
| Account Name | Administrator |
| Account Domain | CORP |
| Logon ID | 0x628FA |
| Exit Status | 0x0 |

## 7. Process Relationship Analysis

The observed process relationship was:

```mermaid
flowchart TD
    A["powershell.exe — Parent PID 0x14cc"]
    B["HOSTNAME.EXE — PID 0x554"]
    C["Event ID 4688 — Process Created"]
    D["Event ID 4689 — Process Terminated"]
    E["Exit Status 0x0"]

    A --> B
    B --> C
    C --> D
    D --> E
```

The hostname utility was launched from PowerShell
and exited successfully.

The process command-line field was empty, which
limited visibility into command-line arguments.

## 8. Wazuh SIEM Investigation

I used Wazuh Discover to locate the corresponding
centralized security events.

### Data Source

```text
wazuh-events-v5*
```

### Query 1 — Process Activity

```text
wazuh.agent.name: "CLIENT01" AND (event.code: "4688" OR event.code: "4689")
```

This query returned 60 matching process events
during the selected time range.

### Query 2 — Specific Process Investigation

```text
wazuh.agent.name: "CLIENT01" AND process.name: "HOSTNAME.EXE"
```

The refined query returned two matching events
associated with the controlled execution.

### Evidence and interpretation

The [Wazuh results](../screenshots/wazuh/04-process-events.png) show two rows for PID 1364. The creation code is visible. A tooltip covers part of the other code, so the termination classification below also relies on the [Windows 4689 record](../screenshots/group-policy/05-event-query.png) and [exit details](../screenshots/group-policy/06-process-exit.png).

### Process records

| Event ID | Process | PID | Activity |
|----------|---------|-----|----------|
| 4688 | HOSTNAME.EXE | 1364 | Creation |
| 4689 (Windows) | HOSTNAME.EXE | 1364 | Termination |

## 9. Cross-Source Event Correlation

Windows Security logs displayed the process ID in
hexadecimal format, while Wazuh displayed the same
identifier in decimal format.

### PowerShell Conversion

```powershell
[Convert]::ToInt32("554", 16)
```

### Expected Output

```text
1364
```

### Correlation Results

| Evidence | Windows Security Log | Wazuh Discover |
|----------|----------------------|----------------|
| Endpoint | CLIENT01 | CLIENT01 |
| Process | HOSTNAME.EXE | HOSTNAME.EXE |
| Process ID | 0x554 | 1364 |
| Creation Event | 4688 | 4688 |
| Termination Event | 4689 | Second row, code partly obscured |

The matching endpoint, executable name, process ID,
and event sequence support correlation between the
local Windows events and centralized SIEM records.

The displayed timestamps differed by approximately
one hour across the two interfaces. Time zone and
timestamp settings require additional verification
before constructing a normalized investigation timeline.

## 10. Security Assessment

| Indicator | Assessment |
|-----------|------------|
| Executable Location | Expected Windows system directory |
| Parent Process | Consistent with controlled execution |
| Process Identifier | Matched across both data sources |
| Exit Status | Successful |
| Execution Context | Authorized lab activity |
| Command-Line Visibility | Limited |
| Final Classification | Benign test activity |

Although hostname discovery can occur during malicious
activity, this execution was intentionally generated
as part of an authorized monitoring test.

## 11. Recommendations

- Enable process command-line auditing after reviewing
  the risk of recording sensitive arguments.
- Maintain centralized endpoint security logging.
- Investigate unexpected parent-child process relationships.
- Correlate process activity with authentication events.
- Standardize investigation timestamps across systems.
- Monitor unusual execution patterns and account activity.

## 12. Investigation Conclusion

The investigation successfully validated process
creation and termination auditing on CLIENT01.

Both events were collected by Wazuh and correlated
with the original Windows Security records.

The activity was classified as authorized and benign.
No remediation was required for the tested execution.

## 13. Skills Demonstrated

- Windows Security Event Analysis
- Process Activity Investigation
- Parent-Child Process Analysis
- Advanced Audit Policy Validation
- PowerShell Log Analysis
- SIEM Query Development
- Event Correlation
- Hexadecimal and Decimal Conversion
- Security Event Classification
- Technical Investigation Reporting

## 14. Lessons Learned

This investigation demonstrated the importance of
correlating endpoint telemetry with centralized
security records.

I learned how differences in process identifier
formats and timestamp presentation can affect
security investigations.

I also identified a visibility gap involving the
empty process command-line field, which provides
an opportunity for future monitoring improvements.

---

[Previous Investigation — SOC-001](SOC-001-failed-logon-analysis.md)

[Group Policy Documentation](../documentation/02-group-policy-security.md)

[Wazuh SIEM Documentation](../documentation/03-wazuh-siem-deployment.md)

[Back to Project Overview](../README.md)
