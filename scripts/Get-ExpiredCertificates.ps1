#Requires -Version 5.1
<#
.SYNOPSIS
Show expired and soon-to-expire certificates without exporting keys.
.EXAMPLE
.\Get-ExpiredCertificates.ps1 -DaysAhead 60
#>
[CmdletBinding()]
param(
    [ValidateRange(0,3650)][int]$DaysAhead = 30,
    [string]$Store = 'Cert:\LocalMachine\My'
)
$ErrorActionPreference = 'Stop'
$now = Get-Date
Get-ChildItem -LiteralPath $Store | Where-Object {
    $_.NotAfter -and $_.NotAfter -le $now.AddDays($DaysAhead)
} | Sort-Object NotAfter | ForEach-Object {
    [pscustomobject]@{
        Computer = $env:COMPUTERNAME
        Store = $Store
        Subject = $_.Subject
        Thumbprint = $_.Thumbprint
        Expires = $_.NotAfter
        DaysLeft = [math]::Floor(($_.NotAfter - $now).TotalDays)
        Status = if ($_.NotAfter -le $now) { 'Expired' } else { 'Expiring' }
    }
}
