#Requires -Version 5.1
<#
.SYNOPSIS
Report local fixed drive capacity. Thresholds refer to percent free.
.EXAMPLE
.\Get-DiskCapacityReport.ps1 -WarningPercent 25 -CriticalPercent 10
#>
[CmdletBinding()]
param(
    [ValidateRange(0,100)][int]$WarningPercent = 20,
    [ValidateRange(0,100)][int]$CriticalPercent = 10
)
$ErrorActionPreference = 'Stop'
if ($CriticalPercent -ge $WarningPercent) { throw 'CriticalPercent must be less than WarningPercent.' }
Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType = 3' | ForEach-Object {
    $pct = if ($_.Size -gt 0 -and $null -ne $_.FreeSpace) { 100.0 * $_.FreeSpace / $_.Size }
    [pscustomobject]@{
        Computer = $env:COMPUTERNAME
        Drive = $_.DeviceID
        Volume = $_.VolumeName
        SizeGiB = if ($null -ne $_.Size) { [math]::Round($_.Size / 1GB, 2) }
        FreeGiB = if ($null -ne $_.FreeSpace) { [math]::Round($_.FreeSpace / 1GB, 2) }
        FreePercent = if ($null -ne $pct) { [math]::Round($pct, 2) }
        Status = if ($null -eq $pct) { 'Unknown' }
                 elseif ($pct -le $CriticalPercent) { 'Critical' }
                 elseif ($pct -le $WarningPercent) { 'Warning' }
                 else { 'OK' }
    }
}
