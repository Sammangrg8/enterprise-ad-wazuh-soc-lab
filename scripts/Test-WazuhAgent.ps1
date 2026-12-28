<#
.SYNOPSIS
    Performs Wazuh agent health diagnostics.

.DESCRIPTION
    Validates the Windows agent service, manager
    connectivity, agent connection state, configuration
    file, and file integrity monitoring configuration.

.NOTES
    Author: Samman Gurung
    Project: Enterprise Active Directory & Wazuh SOC Home Lab
    Run using an elevated PowerShell session.
    Read-only diagnostic script.
#>

[CmdletBinding()]
param(
    [string]$ManagerIP = "192.168.100.20",

    [ValidateRange(1, 65535)]
    [int]$ManagerPort = 1517,

    [string]$AgentPath = "C:\Program Files (x86)\ossec-agent",

    [string]$FIMDirectory = "C:\FIM-Test"
)

$Results = @()

$ConfigFile = Join-Path $AgentPath "ossec.conf"
$StateFile = Join-Path $AgentPath "wazuh-agent.state"
$LogFile = Join-Path $AgentPath "ossec.log"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " WAZUH AGENT HEALTH CHECK" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "Computer Name : $env:COMPUTERNAME"
Write-Host "Wazuh Manager : $ManagerIP"
Write-Host "Manager Port  : $ManagerPort"
Write-Host "Timestamp     : $(Get-Date)"
Write-Host ""

# Check 1 - Wazuh service

try {
    $Service = Get-Service -Name WazuhSvc -ErrorAction Stop

    $Results += [PSCustomObject]@{
        Check = "Wazuh Service"
        Status = if ($Service.Status -eq "Running") {
            "PASS"
        } else {
            "FAIL"
        }
        Detail = $Service.Status
    }
}
catch {
    $Results += [PSCustomObject]@{
        Check  = "Wazuh Service"
        Status = "ERROR"
        Detail = $_.Exception.Message
    }
}

# Check 2 - Manager TCP connectivity

try {
    $Connection = Test-NetConnection `
        -ComputerName $ManagerIP `
        -Port $ManagerPort `
        -InformationLevel Quiet `
        -WarningAction SilentlyContinue `
        -ErrorAction Stop

    $Results += [PSCustomObject]@{
        Check = "Manager Connectivity"
        Status = if ($Connection) {
            "PASS"
        } else {
            "FAIL"
        }
        Detail = if ($Connection) {
            "TCP $ManagerPort reachable"
        } else {
            "TCP $ManagerPort unreachable"
        }
    }
}
catch {
    $Results += [PSCustomObject]@{
        Check  = "Manager Connectivity"
        Status = "ERROR"
        Detail = $_.Exception.Message
    }
}

# Check 3 - Agent connection state

try {
    $State = Get-Content -LiteralPath $StateFile `
        -ErrorAction Stop

    $StatusLine = $State |
        Where-Object { $_ -match '^\s*status\s*=' } |
        Select-Object -First 1

    $Connected = $StatusLine -match "^\s*status\s*=\s*'connected'\s*$"

    $Results += [PSCustomObject]@{
        Check = "Agent Connection"
        Status = if ($Connected) {
            "PASS"
        } else {
            "FAIL"
        }
        Detail = if ($StatusLine) {
            $StatusLine
        } else {
            "Connection state unavailable"
        }
    }
}
catch {
    $Results += [PSCustomObject]@{
        Check  = "Agent Connection"
        Status = "ERROR"
        Detail = $_.Exception.Message
    }
}

# Check 4 - Configuration file

$ConfigExists = Test-Path -LiteralPath $ConfigFile -PathType Leaf

$Results += [PSCustomObject]@{
    Check = "Configuration File"
    Status = if ($ConfigExists) {
        "PASS"
    } else {
        "FAIL"
    }
    Detail = if ($ConfigExists) {
        "ossec.conf found"
    } else {
        "ossec.conf missing"
    }
}

# Check 5 - Real-time FIM configuration

try {
    $ConfigText = Get-Content -LiteralPath $ConfigFile `
        -Raw -ErrorAction Stop

    [xml]$ConfigXML = "<root>$ConfigText</root>"

    $Entries = $ConfigXML.SelectNodes(
        "//syscheck/directories[@realtime='yes']"
    )

    $MatchingEntries = @(
        $Entries | Where-Object {
            $_.InnerText.Trim() -eq $FIMDirectory
        }
    )

    $FIMConfigured = $MatchingEntries.Count -gt 0

    $Results += [PSCustomObject]@{
        Check = "FIM Configuration"
        Status = if ($FIMConfigured) {
            "PASS"
        } else {
            "FAIL"
        }
        Detail = if ($FIMConfigured) {
            "Real-time entry found"
        } else {
            "Real-time entry missing"
        }
    }
}
catch {
    $Results += [PSCustomObject]@{
        Check  = "FIM Configuration"
        Status = "ERROR"
        Detail = $_.Exception.Message
    }
}

# Check 6 - Monitored directory

$DirectoryExists = Test-Path `
    -LiteralPath $FIMDirectory -PathType Container

$Results += [PSCustomObject]@{
    Check = "Monitored Directory"
    Status = if ($DirectoryExists) {
        "PASS"
    } else {
        "FAIL"
    }
    Detail = $FIMDirectory
}

# Check 7 - Agent log file

$LogExists = Test-Path -LiteralPath $LogFile -PathType Leaf

$Results += [PSCustomObject]@{
    Check = "Agent Log File"
    Status = if ($LogExists) {
        "PASS"
    } else {
        "FAIL"
    }
    Detail = if ($LogExists) {
        "ossec.log found"
    } else {
        "ossec.log missing"
    }
}

# Display diagnostic results

$Results | Format-Table -AutoSize -Wrap

$Passed = @($Results | Where-Object Status -eq "PASS").Count
$Failed = @($Results | Where-Object Status -eq "FAIL").Count
$Errors = @($Results | Where-Object Status -eq "ERROR").Count

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " WAZUH HEALTH CHECK SUMMARY" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "Total Checks : $($Results.Count)"
Write-Host "Passed       : $Passed" -ForegroundColor Green
Write-Host "Failed       : $Failed" -ForegroundColor Red
Write-Host "Errors       : $Errors" -ForegroundColor Red

if ($Passed -eq $Results.Count) {
    Write-Host "`nAll Wazuh health checks passed." `
        -ForegroundColor Green
}
else {
    Write-Host "`nReview the diagnostic results." `
        -ForegroundColor Yellow
}
