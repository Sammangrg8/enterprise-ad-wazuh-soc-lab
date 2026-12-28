# SOC-003 — File Integrity Monitoring and Unauthorized Modification Simulation

## Case Information

| Field | Details |
|-------|---------|
| Case ID | SOC-003 |
| Analyst | Samman Gurung |
| Investigation Date | December 27, 2026 |
| Organization | Gurung Technologies |
| Environment | Controlled Cybersecurity Lab |
| Endpoint | CLIENT01 |
| Agent ID | 002 |
| SIEM Platform | Wazuh 5.0 |
| Detection Method | File Integrity Monitoring |
| Hash Algorithm | SHA-256 |
| Classification | Authorized Security Simulation |
| Status | Closed |

## 1. Executive Summary

I configured real-time File Integrity Monitoring (FIM)
on a Windows 11 workstation using Wazuh.

I simulated the creation, unauthorized modification,
and deletion of a confidential test document.

The investigation successfully demonstrated file
change detection, SHA-256 hash comparison, and
centralized security event collection.

All three file operations were recorded in Wazuh
Discover.

## 2. Investigation Objectives

- Configure real-time file integrity monitoring.
- Establish a baseline file hash.
- Simulate unauthorized file modification.
- Identify changes in file size and SHA-256 values.
- Detect file deletion.
- Correlate endpoint evidence with SIEM records.

## 3. Tools and Technologies

- Windows 11 Enterprise
- Windows PowerShell
- Wazuh Agent
- Wazuh Manager
- Wazuh Discover
- SHA-256
- File Integrity Monitoring

## 4. File Integrity Monitoring Configuration

I created a dedicated testing directory on CLIENT01
to monitor controlled file activity.

### Monitored Directory

```text
C:\FIM-Test
```

### Create Testing Directory

```powershell
New-Item -Path "C:\FIM-Test" -ItemType Directory
```

### Wazuh Agent Configuration File

```text
C:\Program Files (x86)\ossec-agent\ossec.conf
```

I backed up the original configuration before
modifying the monitoring settings.

### Real-Time Monitoring Configuration

I added the following entry inside the existing
syscheck configuration section.

```xml
<directories realtime="yes">C:\FIM-Test</directories>
```

### Restart Wazuh Agent

```powershell
Restart-Service WazuhSvc
Get-Service WazuhSvc
```

### Validate Monitoring Service

The agent logs confirmed that real-time monitoring
had started after manager connectivity was restored.

```text
Real-time file integrity monitoring started.
```

## 5. Phase One — File Creation

I created a test document to establish a baseline
for the investigation.

### PowerShell Command

```powershell
New-Item -Path "C:\FIM-Test\confidential.txt" `
-ItemType File `
-Value "Gurung Technologies - Confidential Test Document"
```

### Verify File Contents

```powershell
Get-Content "C:\FIM-Test\confidential.txt"
```

### Original File Contents

```text
Gurung Technologies - Confidential Test Document
```

### Calculate Baseline Hash

```powershell
Get-FileHash "C:\FIM-Test\confidential.txt" `
-Algorithm SHA256 | Format-List
```

### Baseline Evidence

| Property | Value |
|----------|-------|
| File Name | confidential.txt |
| File Size | 48 bytes |
| Algorithm | SHA-256 |
| Wazuh Event Action | created |

### Original SHA-256 Hash

```text
CF11AE2BD7826B3C416076979B75BBE633C1E1FD46BAB6D51C86E56BC61B9588
```

Wazuh successfully recorded the creation of the
monitored file.

## 6. Phase Two — Unauthorized Modification Simulation

I simulated an unauthorized modification by appending
additional content to the test document.

### Store Original Hash

```powershell
$OriginalHash = (Get-FileHash `
"C:\FIM-Test\confidential.txt").Hash
```

### Modify Test File

```powershell
Add-Content -Path "C:\FIM-Test\confidential.txt" `
-Value "`r`nUnauthorized modification - Security Test"
```

### Review Modified Contents

```powershell
Get-Content "C:\FIM-Test\confidential.txt"
```

### Modified File Contents

```text
Gurung Technologies - Confidential Test Document
Unauthorized modification - Security Test
```

### Calculate Modified Hash

```powershell
$ModifiedHash = (Get-FileHash `
"C:\FIM-Test\confidential.txt").Hash
```

### Compare File Hashes

```powershell
Write-Output "Original Hash: $OriginalHash"
Write-Output "Modified Hash: $ModifiedHash"
Write-Output "File Changed: $($OriginalHash -ne $ModifiedHash)"
```

### Observed Result

```text
File Changed: True
```

### Modified SHA-256 Hash

```text
D48B734C473C5993E0133A6EBCF453EC9D39853A3176654142758FEF6EBF932E
```

## 7. File Integrity Comparison

| Property | Original File | Modified File |
|----------|---------------|---------------|
| File Name | confidential.txt | confidential.txt |
| File Size | 48 bytes | 93 bytes |
| SHA-256 Prefix | CF11AE2B | D48B734C |
| File Integrity | Baseline | Changed |
| Wazuh Action | created | modified |

### Analysis

The file increased in size by 45 bytes.

The SHA-256 hash changed after additional content
was appended to the document.

The independently calculated PowerShell hashes
matched the corresponding SHA-256 values recorded
by Wazuh.

This confirmed that Wazuh captured the content
modification successfully.

## 8. Phase Three — File Deletion

I deleted the designated test document to validate
file deletion monitoring.

### Delete Test Document

```powershell
Remove-Item -LiteralPath "C:\FIM-Test\confidential.txt"
```

### Verify File Deletion

```powershell
Test-Path "C:\FIM-Test\confidential.txt"
```

### Observed Result

```text
False
```

The result confirmed that the test file was no
longer present at the monitored path.

Wazuh recorded a corresponding deletion event.

## 9. Wazuh SIEM Investigation

I investigated the collected file integrity events
using Wazuh Discover.

### Data Source

```text
wazuh-events-v5*
```

### Investigation Query

```text
wazuh.agent.name: "CLIENT01" AND file.path: *confidential.txt
```

### Investigation Fields

| Field | Purpose |
|-------|---------|
| @timestamp | Event timeline |
| wazuh.agent.name | Endpoint identification |
| event.action | File operation |
| file.path | Monitored file location |
| file.size | File size comparison |
| file.hash.sha256 | File integrity verification |
| event.changed_fields | Modified attributes |

## 10. Investigation Timeline

[View the three Wazuh file records](../screenshots/wazuh/06-file-integrity.png)

The following timestamps are displayed in Wazuh
Discover on December 27, 2026.

| Time | Event Action | File Size | Result |
|------|--------------|-----------|--------|
| 17:36:48 | Created | 48 bytes | Detected |
| 17:41:28 | Modified | 93 bytes | Detected |
| 17:51:10 | Deleted | 93 bytes* | Detected |

*The deletion event retained the last recorded
file size and hash.

The workstation and dashboard displayed different
local times. This timeline uses the dashboard
timestamps consistently.

## 11. Detection Workflow

```mermaid
flowchart TD
    A["Create confidential.txt"]
    B["Establish SHA-256 baseline"]
    C["Modify file contents"]
    D["Detect hash and size changes"]
    E["Delete test file"]
    F["Record deletion event"]
    G["Investigate in Wazuh Discover"]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
```

## 12. Detection Validation

| Security Test | Result |
|---------------|--------|
| Real-Time FIM Configuration | Passed |
| File Creation Detection | Passed |
| File Modification Detection | Passed |
| File Deletion Detection | Passed |
| SHA-256 Hash Collection | Passed |
| File Size Change Detection | Passed |
| Centralized Event Collection | Passed |

All three planned file operations were detected
during the controlled test.

## 13. Security Impact Assessment

In a production environment, unexpected changes
to sensitive files could indicate:

- Unauthorized document modification.
- Insider threat activity.
- Data manipulation.
- Accidental file deletion.
- Malware-related file changes.
- Ransomware-related activity.

Additional evidence would be required to determine
the responsible user, process, and intent.

The activity in this investigation was an authorized
security simulation.

## 14. Recommended Security Controls

- Enable file integrity monitoring for sensitive directories.
- Establish trusted file integrity baselines.
- Restrict file permissions using least privilege.
- Investigate unexpected modifications and deletions.
- Maintain tested and protected backups.
- Configure alerts for critical file changes.
- Collect user and process attribution where appropriate.
- Correlate file events with endpoint security telemetry.

## 15. Investigation Limitations

The investigation confirmed file change detection
and centralized event collection.

The collected evidence did not independently establish
the responsible user or process for each file operation.

Future testing should evaluate user attribution,
alert generation, and incident response workflows.

## 16. Investigation Conclusion

Wazuh successfully recorded the creation,
modification, and deletion of a monitored file
on CLIENT01.

PowerShell SHA-256 calculations independently
confirmed the file integrity change.

The investigation demonstrated how endpoint
monitoring and centralized security analysis can
support the detection and investigation of
unexpected file activity.

## 17. Skills Demonstrated

- File Integrity Monitoring
- SHA-256 Hash Analysis
- Digital Forensics Fundamentals
- PowerShell Administration
- SIEM Investigation
- Endpoint Security Monitoring
- Security Event Correlation
- Incident Timeline Analysis
- Risk Assessment
- Technical Reporting

## 18. Lessons Learned

This investigation demonstrated the importance
of maintaining trusted file baselines and monitoring
changes to sensitive information.

I learned how to validate security telemetry by
comparing endpoint evidence with centralized
SIEM records.

I also learned that detecting a file change is
only one part of an investigation. Determining
who performed the action and whether it was
authorized requires additional evidence.

---

[Previous Investigation — SOC-002](SOC-002-process-activity-analysis.md)

[Wazuh SIEM Documentation](../documentation/03-wazuh-siem-deployment.md)

[Back to Project Overview](../README.md)
