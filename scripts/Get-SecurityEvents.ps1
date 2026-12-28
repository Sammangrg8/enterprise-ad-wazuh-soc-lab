<#
.SYNOPSIS
    Retrieves and summarizes Windows Security events.

.DESCRIPTION
    Collects authentication and process activity events
    from the local Windows Security event log.

.NOTES
    Author: Samman Gurung
    Project: Enterprise Active Directory & Wazuh SOC Home Lab
    Run using an elevated PowerShell session.

.EXAMPLE
    .\Get-SecurityEvents.ps1 -Hours 24
#>

[CmdletBinding()]
param(
    [ValidateRange(1, 168)]
    [int]$Hours = 24,

    [ValidateRange(1, 100)]
    [int]$DisplayCount = 10
)

$StartTime = (Get-Date).AddHours(-$Hours)
$EndTime = Get-Date

$EventTypes = [ordered]@{
    "4624" = "Successful Logon"
    "4625" = "Failed Logon"
    "4688" = "Process Creation"
    "4689" = "Process Termination"
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " WINDOWS SECURITY EVENT ANALYSIS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "Computer Name : $env:COMPUTERNAME"
Write-Host "Analysis Range: Last $Hours hours"
Write-Host "Start Time    : $StartTime"
Write-Host "End Time      : $EndTime"
Write-Host ""

# Retrieve relevant security events

$Filter = @{
    LogName   = "Security"
    Id        = 4624, 4625, 4688, 4689
    StartTime = $StartTime
    EndTime   = $EndTime
}

try {
    $Events = @(Get-WinEvent -FilterHashtable $Filter `
        -ErrorAction Stop)
}
catch {
    if ($_.FullyQualifiedErrorId -like "NoMatchingEventsFound*") {
        Write-Host "No matching security events found." `
            -ForegroundColor Yellow
        return
    }

    Write-Error "Unable to retrieve Security events: $($_.Exception.Message)"
    return
}

# Generate event summary

$Summary = foreach ($EventID in $EventTypes.Keys) {

    $MatchingEvents = @(
        $Events | Where-Object {
            $_.Id -eq [int]$EventID
        }
    )

    [PSCustomObject]@{
        EventID     = $EventID
        Description = $EventTypes[$EventID]
        Count       = $MatchingEvents.Count
    }
}

Write-Host "SECURITY EVENT SUMMARY" -ForegroundColor Cyan

$Summary | Format-Table -AutoSize

# Extract relevant event data

function Get-LabEventDetails {
    param(
        [Parameter(Mandatory)]
        $EventRecord
    )

    [xml]$EventXML = $EventRecord.ToXml()

    $Fields = @{}

    foreach ($Item in $EventXML.Event.EventData.Data) {
        $Fields[$Item.Name] = $Item.InnerText
    }

    return $Fields
}

# Analyze failed logon events

$FailedLogons = @(
    $Events | Where-Object { $_.Id -eq 4625 }
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " RECENT FAILED LOGONS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

if ($FailedLogons.Count -gt 0) {

    $LogonDetails = foreach ($Event in (
        $FailedLogons | Select-Object -First $DisplayCount
    )) {

        $Data = Get-LabEventDetails -EventRecord $Event

        [PSCustomObject]@{
            Time       = $Event.TimeCreated
            Account    = $Data["TargetUserName"]
            SourceIP   = $Data["IpAddress"]
            LogonType  = $Data["LogonType"]
            Status     = $Data["Status"]
        }
    }

    $LogonDetails | Format-Table -AutoSize -Wrap
}
else {
    Write-Host "No failed logons found." -ForegroundColor Green
}

# Analyze process creation events

$ProcessEvents = @(
    $Events | Where-Object { $_.Id -eq 4688 }
)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " RECENT PROCESS CREATION EVENTS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

if ($ProcessEvents.Count -gt 0) {

    $ProcessDetails = foreach ($Event in (
        $ProcessEvents | Select-Object -First $DisplayCount
    )) {

        $Data = Get-LabEventDetails -EventRecord $Event

        [PSCustomObject]@{
            Time       = $Event.TimeCreated
            Process    = $Data["NewProcessName"]
            ProcessID  = $Data["NewProcessId"]
            Account    = $Data["SubjectUserName"]
        }
    }

    $ProcessDetails | Format-Table -AutoSize -Wrap
}
else {
    Write-Host "No process creation events found." `
        -ForegroundColor Yellow
}

# Final analysis summary

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " ANALYSIS COMPLETED" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "Total Events Reviewed : $($Events.Count)"
Write-Host "Failed Logons         : $($FailedLogons.Count)"
Write-Host "Processes Created     : $($ProcessEvents.Count)"

Write-Host "`nSecurity event analysis completed." `
    -ForegroundColor Green
