# Group Policy security evidence

On December 27, 2026, I verified that CLIENT01 received three workstation policies from DC01. I then checked the effective audit settings and matched a test process to its exit record in the Windows Security log.

[Group Policy setup](../../documentation/02-group-policy-security.md) · [SOC-002 process investigation](../../investigations/SOC-002-process-activity-analysis.md) · [Evidence index](../README.md)

## Computer policy refresh

The computer policy update completed successfully. I used `gpresult /scope computer /r` to check which policies applied.

![Successful computer policy refresh and gpresult command](01-policy-refresh.png)

## Applied Group Policy Objects

CLIENT01 was in the Workstations OU under Gurung Technologies. The report lists DC01.corp.gurung.test as the source and shows the AutoLock, Defender and Advanced Auditing policies alongside Default Domain Policy.

![CLIENT01 computer settings and applied policies](02-applied-policies.png)

This report confirms policy application. The captures do not show the lock timeout or the running state of Microsoft Defender.

## Effective audit settings

On CLIENT01, `auditpol` reported **Success** for both Process Creation and Process Termination.

![Effective audit settings for process creation and termination](03-process-auditing.png)

## Process creation and exit

I ran `hostname.exe` from PowerShell and searched the previous five minutes of the Security log for events 4688 and 4689 containing that executable name.

The creation excerpt shows PowerShell starting `HOSTNAME.EXE` with process ID `0x554`. The event header is outside this excerpt.

![New process ID, executable path and PowerShell parent](04-process-creation.png)

The query returned event **4689** at 3:45:52 PM. The two excerpts below show the event header and process details from the same terminal capture.

![CLIENT01 hostname, Security log query and event 4689](05-event-query.png)

![HOSTNAME.EXE exit details with process ID 0x554 and exit status 0x0](06-process-exit.png)

The executable path and process ID match across both records. The exit status was `0x0`.
