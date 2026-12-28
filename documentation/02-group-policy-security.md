# 02 — Group Policy and Workstation Security

[View applied policies and process audit evidence](../screenshots/group-policy/)

## Objective

Implement centralized workstation security policies using
Active Directory Group Policy to improve endpoint protection,
enforce workstation locking, and increase security visibility.

## Environment

| Component | Configuration |
|-----------|---------------|
| Domain Controller | DC01 |
| Domain | corp.gurung.test |
| Target Workstation | CLIENT01 |
| Operating System | Windows 11 Enterprise |
| Parent OU | Gurung Technologies |
| Target OU | Workstations |
| Management Tool | Group Policy Management Console |

## 1. Group Policy Deployment

I deployed three workstation security Group Policy Objects
to manage security settings centrally.

| Group Policy Object | Security Purpose |
|---------------------|------------------|
| GPO-Workstation-AutoLock | Automatic workstation locking |
| GPO-Workstation-Defender | Microsoft Defender configuration |
| GPO-Workstation-Advanced-Auditing | Advanced security auditing |

## 2. Automatic Workstation Locking

### Policy Name

`GPO-Workstation-AutoLock`

### Purpose

Reduce the risk of unauthorized physical access to
unattended workstations.

### Security Benefits

- Protect unattended user sessions.
- Reduce unauthorized workstation access.
- Enforce centralized workstation security standards.

## 3. Microsoft Defender Configuration

### Policy Name

`GPO-Workstation-Defender`

### Purpose

Manage Microsoft Defender security settings through
centralized Group Policy.

### Security Benefits

- Centralized endpoint protection management.
- Consistent workstation security configuration.
- Improved malware protection capabilities.

## 4. Advanced Audit Policy Configuration

### Policy Name

`GPO-Workstation-Advanced-Auditing`

### Purpose

Improve visibility into workstation activity and support
security investigations through Windows Security logs.

### Verified Audit Settings

| Audit Subcategory | Setting |
|-------------------|---------|
| Process Creation | Success |
| Process Termination | Success |

### Relevant Windows Security Events

| Event ID | Description |
|----------|-------------|
| 4625 | Failed account logon |
| 4688 | A new process was created |
| 4689 | A process exited |

## 5. Group Policy Validation

I refreshed computer policies and verified which Group
Policy Objects were applied to CLIENT01.

### Refresh Group Policy

```powershell
gpupdate /target:computer /force
```

### Verify Applied Group Policies

```powershell
gpresult /scope computer /r
```

### Observed Results

- GPO-Workstation-AutoLock
- GPO-Workstation-Defender
- GPO-Workstation-Advanced-Auditing
- Default Domain Policy

All three custom workstation policies appeared in the
Applied Group Policy Objects list.

## 6. Advanced Auditing Validation

I verified the effective audit settings using PowerShell.

```powershell
auditpol /get /subcategory:"Process Creation"
```

```powershell
auditpol /get /subcategory:"Process Termination"
```

Both audit subcategories returned Success.

## 7. Process Monitoring Test

I executed a standard Windows command to generate
process creation and termination events.

```powershell
hostname.exe
```

I then queried the Windows Security event log.

```powershell
Get-WinEvent -FilterHashtable @{
    LogName = 'Security'
    ID = 4688,4689
    StartTime = (Get-Date).AddMinutes(-5)
} | Where-Object {
    $_.Message -like '*hostname.exe*'
} | Format-List TimeCreated,Id,Message
```

### Observed Results

| Property | Result |
|----------|--------|
| Process Name | HOSTNAME.EXE |
| Parent Process | powershell.exe |
| Process Creation | Event ID 4688 |
| Process Termination | Event ID 4689 |
| Exit Status | 0x0 |
| SIEM Ingestion | Verified in Wazuh Discover |

The corresponding process events were successfully
collected and displayed in Wazuh Discover.

## 8. Validation Summary

| Security Control | Validation Status |
|------------------|-------------------|
| Automatic Lock GPO | Applied |
| Microsoft Defender GPO | Applied |
| Advanced Auditing GPO | Applied |
| Process Creation Auditing | Verified |
| Process Termination Auditing | Verified |
| Wazuh Event Collection | Verified |

## Skills Demonstrated

- Group Policy Management
- Endpoint Security Administration
- Advanced Audit Policy Configuration
- Windows Security Event Analysis
- PowerShell Administration
- SIEM Event Validation

## Lessons Learned

This exercise demonstrated how centralized Group Policy
supports consistent workstation security configuration.

I also learned how to validate effective audit settings,
generate controlled test events, and verify their
collection in a centralized SIEM.

---

[Previous — Active Directory Deployment](01-active-directory-deployment.md)

[Back to Project Overview](../README.md)
