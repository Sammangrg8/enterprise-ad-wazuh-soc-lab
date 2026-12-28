<#
.SYNOPSIS
    Performs Active Directory workstation health checks.

.DESCRIPTION
    Validates domain membership, DNS resolution,
    domain controller connectivity, Netlogon service
    status, and the computer secure channel.

.AUTHOR
    Samman Gurung

.PROJECT
    Enterprise Active Directory & Wazuh SOC Home Lab

.NOTES
    Run on a Windows domain member workstation.
    Use an elevated PowerShell session.
    This script performs read-only diagnostic checks.
#>

[CmdletBinding()]
param(
    [string]$DomainName = "corp.gurung.test",

    [string]$DomainController = "DC01.corp.gurung.test",

    [string]$ExpectedDCIP = "192.168.100.10"
)

$Results = @()

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " ACTIVE DIRECTORY HEALTH CHECK" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "Computer Name : $env:COMPUTERNAME"
Write-Host "Domain        : $DomainName"
Write-Host "Controller    : $DomainController"
Write-Host "Timestamp     : $(Get-Date)"
Write-Host ""

# Check 1 - Domain membership

try {
    $Computer = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop

    if ($Computer.PartOfDomain -and $Computer.Domain -eq $DomainName) {
        $Status = "PASS"
    }
    else {
        $Status = "FAIL"
    }

    $Results += [PSCustomObject]@{
        Check  = "Domain Membership"
        Status = $Status
        Detail = $Computer.Domain
    }
}
catch {
    $Results += [PSCustomObject]@{
        Check  = "Domain Membership"
        Status = "ERROR"
        Detail = $_.Exception.Message
    }
}

# Check 2 - DNS resolution

try {
    $DNS = Resolve-DnsName -Name $DomainController `
        -Type A -ErrorAction Stop

    $Addresses = @($DNS.IPAddress | Where-Object { $_ })

    if ($Addresses -contains $ExpectedDCIP) {
        $Status = "PASS"
    }
    else {
        $Status = "FAIL"
    }

    $Results += [PSCustomObject]@{
        Check  = "DNS Resolution"
        Status = $Status
        Detail = $Addresses -join ", "
    }
}
catch {
    $Results += [PSCustomObject]@{
        Check  = "DNS Resolution"
        Status = "ERROR"
        Detail = $_.Exception.Message
    }
}

# Check 3 - Domain controller connectivity

try {
    $Ping = Test-Connection -ComputerName $ExpectedDCIP `
        -Count 2 -Quiet -ErrorAction Stop

    if ($Ping) {
        $Status = "PASS"
        $Detail = "ICMP reply received"
    }
    else {
        $Status = "WARN"
        $Detail = "No ICMP reply"
    }

    $Results += [PSCustomObject]@{
        Check  = "DC Connectivity"
        Status = $Status
        Detail = $Detail
    }
}
catch {
    $Results += [PSCustomObject]@{
        Check  = "DC Connectivity"
        Status = "ERROR"
        Detail = $_.Exception.Message
    }
}

# Check 4 - Netlogon service

try {
    $Netlogon = Get-Service -Name Netlogon -ErrorAction Stop

    if ($Netlogon.Status -eq "Running") {
        $Status = "PASS"
    }
    else {
        $Status = "FAIL"
    }

    $Results += [PSCustomObject]@{
        Check  = "Netlogon Service"
        Status = $Status
        Detail = $Netlogon.Status
    }
}
catch {
    $Results += [PSCustomObject]@{
        Check  = "Netlogon Service"
        Status = "ERROR"
        Detail = $_.Exception.Message
    }
}

# Check 5 - Active Directory secure channel

try {
    $SecureChannel = Test-ComputerSecureChannel `
        -Server $DomainController -ErrorAction Stop

    if ($SecureChannel) {
        $Status = "PASS"
        $Detail = "Secure channel healthy"
    }
    else {
        $Status = "FAIL"
        $Detail = "Secure channel validation failed"
    }

    $Results += [PSCustomObject]@{
        Check  = "Secure Channel"
        Status = $Status
        Detail = $Detail
    }
}
catch {
    $Results += [PSCustomObject]@{
        Check  = "Secure Channel"
        Status = "ERROR"
        Detail = $_.Exception.Message
    }
}

# Display diagnostic results

$Results | Format-Table -AutoSize -Wrap

$Passed = @($Results | Where-Object Status -eq "PASS").Count
$Failed = @($Results | Where-Object Status -eq "FAIL").Count
$Warnings = @($Results | Where-Object Status -eq "WARN").Count
$Errors = @($Results | Where-Object Status -eq "ERROR").Count

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " HEALTH CHECK SUMMARY" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "Total Checks : $($Results.Count)"
Write-Host "Passed       : $Passed" -ForegroundColor Green
Write-Host "Failed       : $Failed" -ForegroundColor Red
Write-Host "Warnings     : $Warnings" -ForegroundColor Yellow
Write-Host "Errors       : $Errors" -ForegroundColor Red

if ($Passed -eq $Results.Count) {
    Write-Host "`nAll domain health checks passed." -ForegroundColor Green
}
else {
    Write-Host "`nReview the diagnostic results." -ForegroundColor Yellow
}
