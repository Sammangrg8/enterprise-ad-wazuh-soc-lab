# SOC-001 — Failed Windows Logon Investigation

## Case Information

| Field | Details |
|-------|---------|
| Case ID | SOC-001 |
| Analyst | Samman Gurung |
| Investigation Date | December 27, 2026 |
| Organization | Gurung Technologies |
| Environment | Controlled Cybersecurity Lab |
| Affected Endpoint | CLIENT01 |
| Operating System | Windows 11 Enterprise |
| Event ID | 4625 |
| Category | Authentication Failure |
| Initial Severity | Low |
| Investigation Status | Lab Analysis Completed |

## 1. Executive Summary

I investigated a failed authentication event generated
on a domain-joined Windows workstation within my
Active Directory home lab.

The investigation focused on identifying authentication
details, reviewing Windows Security logs, and assessing
whether the available evidence indicated suspicious
authentication activity.

## 2. Investigation Objectives

- Identify failed authentication events.
- Examine authentication mechanisms.
- Determine the reported source address.
- Evaluate potential indicators of unauthorized access.
- Document findings and recommend monitoring improvements.

## 3. Tools and Technologies

- Windows Event Viewer
- Windows PowerShell
- Active Directory
- Windows Security Event Logs
- Wazuh SIEM

## 4. Evidence Collection

I reviewed Windows Security events associated with
failed authentication attempts on CLIENT01.

### PowerShell Investigation Query

```powershell
Get-WinEvent -FilterHashtable @{
    LogName = 'Security'
    ID = 4625
} -MaxEvents 10 |
Format-List TimeCreated, Id, Message
```

### Observed Event Details

| Event Field | Observed Value |
|-------------|----------------|
| Event ID | 4625 |
| Event Description | An account failed to log on |
| Workstation Name | CLIENT01 |
| Source Network Address | ::1 |
| Source Port | 0 |
| Logon Process | seclogo |
| Authentication Package | Negotiate |
| Key Length | 0 |

### Wazuh finding

The [Wazuh finding](../screenshots/wazuh/03-client01-logon.png) shows a low-severity failed sign-in for `NoSuchLabUser927` on CLIENT01. The local event summary above lacks a timestamp and target account, so I cannot establish that it describes the same attempt. Matching the account and normalized timestamps would help confirm the connection.

## 5. Evidence Analysis

### Source Network Address

The recorded source address was `::1`, the IPv6
loopback address.

This indicates that Windows recorded the authentication
request as originating locally on CLIENT01.

### Authentication Package

The authentication package was recorded as Negotiate.

The available event details did not establish which
underlying authentication protocol was ultimately used.

### Logon Process

The recorded logon process was `seclogo`, which is
associated with secondary logon activity.

Additional process and account information would be
required to establish the exact initiating action.

## 6. SIEM Investigation Query

The following DQL query can be used to investigate
corresponding failed logon events in Wazuh Discover.

### Data Source

```text
wazuh-events-v5*
```

### Search Query

```text
wazuh.agent.name: "CLIENT01" AND event.code: "4625"
```

### Additional Correlation Queries

Successful authentication events:

```text
wazuh.agent.name: "CLIENT01" AND event.code: "4624"
```

Process creation events:

```text
wazuh.agent.name: "CLIENT01" AND event.code: "4688"
```

These queries support further investigation of
authentication activity and related processes.

## 7. Risk Assessment

| Indicator | Assessment |
|-----------|------------|
| Failed Authentication | Observed |
| Local Source Address | Observed |
| External Source Address | Not observed in reviewed event |
| Repeated Authentication Failures | Not established |
| Successful Unauthorized Access | Not established |
| Confirmed Account Compromise | Not established |
| Initial Risk Rating | Low |

The reviewed event provides evidence of an authentication
failure. Additional evidence would be required to
classify the activity as malicious.

## 8. Recommended Investigation Actions

- Review the affected account and failure reason.
- Examine event status and substatus codes.
- Check for repeated failed authentication attempts.
- Correlate failed and successful logon events.
- Review associated process creation events.
- Verify centralized collection of authentication logs.
- Investigate unexpected account lockouts.

## 9. Recommended Security Controls

- Maintain centralized authentication logging.
- Configure appropriate account lockout policies.
- Monitor repeated authentication failures.
- Restrict unnecessary administrative privileges.
- Implement multifactor authentication where supported.
- Review authentication activity regularly.

## 10. Investigation Conclusion

The investigation confirmed a failed Windows
authentication event on CLIENT01.

The recorded IPv6 loopback address indicated a local
authentication request. The available evidence was
insufficient to establish malicious activity or
account compromise.

This investigation demonstrated the importance of
examining individual event fields and correlating
multiple sources of evidence before reaching a
security conclusion.

## 11. Skills Demonstrated

- Windows Security Event Analysis
- Authentication Log Investigation
- PowerShell Log Collection
- SIEM Query Development
- Security Event Triage
- Risk Assessment
- Incident Documentation

## 12. Lessons Learned

A failed authentication event can have several
possible causes, including incorrect credentials,
application behavior, and unauthorized access attempts.

Effective security investigations require context,
event correlation, and evidence-based conclusions.

---

[Active Directory Documentation](../documentation/01-active-directory-deployment.md)

[Wazuh SIEM Documentation](../documentation/03-wazuh-siem-deployment.md)

[Back to Project Overview](../README.md)
