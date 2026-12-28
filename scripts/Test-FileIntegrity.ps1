<#
.SYNOPSIS
    Performs SHA-256 file integrity verification.

.DESCRIPTION
    Calculates the current file hash and compares it
    against a supplied trusted baseline.

.NOTES
    Author: Samman Gurung
    Project: Enterprise Active Directory & Wazuh SOC Home Lab

.EXAMPLE
    .\Test-FileIntegrity.ps1 -FilePath "C:\FIM-Test\test.txt"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$FilePath,

    [ValidatePattern('^[A-Fa-f0-9]{64}$')]
    [string]$ExpectedHash
)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " FILE INTEGRITY VERIFICATION" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "Computer Name : $env:COMPUTERNAME"
Write-Host "Timestamp     : $(Get-Date)"
Write-Host "File Path     : $FilePath"
Write-Host "Algorithm     : SHA256"
Write-Host ""

try {
    # Verify file existence

    if (-not (Test-Path -LiteralPath $FilePath `
        -PathType Leaf -ErrorAction Stop)) {

        Write-Host "File Status : MISSING" -ForegroundColor Red
        Write-Host "The specified file was not found." `
            -ForegroundColor Yellow

        return
    }

    # Retrieve file metadata

    $File = Get-Item -LiteralPath $FilePath -ErrorAction Stop

    # Calculate SHA-256 hash

    $CurrentHash = (Get-FileHash `
        -LiteralPath $FilePath `
        -Algorithm SHA256 `
        -ErrorAction Stop).Hash

    Write-Host "File Name     : $($File.Name)"
    Write-Host "File Size     : $($File.Length) bytes"
    Write-Host "Last Modified : $($File.LastWriteTime)"
    Write-Host ""

    Write-Host "CURRENT SHA-256 HASH" -ForegroundColor Cyan
    Write-Host $CurrentHash
    Write-Host ""

    # Compare against trusted baseline

    if ($ExpectedHash) {

        Write-Host "EXPECTED SHA-256 HASH" -ForegroundColor Cyan
        Write-Host $ExpectedHash
        Write-Host ""

        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host " INTEGRITY CHECK RESULTS" -ForegroundColor Cyan
        Write-Host "========================================" -ForegroundColor Cyan

        if ($CurrentHash -eq $ExpectedHash) {

            Write-Host "Hash Match       : TRUE" `
                -ForegroundColor Green

            Write-Host "Integrity Status : VERIFIED" `
                -ForegroundColor Green

            Write-Host "File content matches the baseline." `
                -ForegroundColor Green
        }
        else {

            Write-Host "Hash Match       : FALSE" `
                -ForegroundColor Red

            Write-Host "Integrity Status : MISMATCH" `
                -ForegroundColor Red

            Write-Host "File content differs from the baseline." `
                -ForegroundColor Yellow

            Write-Host "Further investigation recommended." `
                -ForegroundColor Yellow
        }
    }
    else {

        Write-Host "Hash calculated successfully." `
            -ForegroundColor Green

        Write-Host "No baseline supplied for comparison." `
            -ForegroundColor Yellow
    }
}
catch {
    Write-Host "ERROR: $($_.Exception.Message)" `
        -ForegroundColor Red
}
