#Requires -Version 5.1
<#
.SYNOPSIS
Report local Windows hardware and operating system information.
.EXAMPLE
.\Get-ServerInventory.ps1
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$cs = Get-CimInstance -ClassName Win32_ComputerSystem
$os = Get-CimInstance -ClassName Win32_OperatingSystem
[pscustomobject]@{
    Computer = $cs.Name
    Domain = $cs.Domain
    Manufacturer = $cs.Manufacturer
    Model = $cs.Model
    LogicalProcessors = $cs.NumberOfLogicalProcessors
    MemoryGiB = [math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
    OS = $os.Caption
    Version = $os.Version
    Build = $os.BuildNumber
    LastBoot = $os.LastBootUpTime
    UptimeDays = [math]::Round(((Get-Date) - $os.LastBootUpTime).TotalDays, 2)
}
