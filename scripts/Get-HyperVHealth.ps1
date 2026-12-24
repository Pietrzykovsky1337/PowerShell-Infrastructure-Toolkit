#Requires -Version 5.1
<#
.SYNOPSIS
Review local VM status, resources and checkpoint age.
.EXAMPLE
.\Get-HyperVHealth.ps1 -CheckpointDays 7
#>
[CmdletBinding()]
param([ValidateRange(1,3650)][int]$CheckpointDays = 7)
$ErrorActionPreference = 'Stop'
$now = Get-Date
Get-VM | ForEach-Object {
    $vm = $_
    $points = @(Get-VMSnapshot -VM $vm | Sort-Object CreationTime)
    $oldest = if ($points.Count) { $points[0].CreationTime }
    [pscustomobject]@{
        HostName = $vm.ComputerName
        VMName = $vm.Name
        State = $vm.State
        Status = $vm.Status
        CPUPercent = $vm.CPUUsage
        AssignedGiB = [math]::Round($vm.MemoryAssigned / 1GB, 2)
        Uptime = $vm.Uptime
        Checkpoints = $points.Count
        OldestCheckpoint = $oldest
        OldCheckpoint = [bool]($oldest -and $oldest -lt $now.AddDays(-$CheckpointDays))
    }
}
