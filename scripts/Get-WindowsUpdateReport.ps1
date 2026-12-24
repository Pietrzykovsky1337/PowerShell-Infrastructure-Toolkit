#Requires -Version 5.1
<#
.SYNOPSIS
Read recent local Windows Update Agent history, including failed attempts.
.EXAMPLE
.\Get-WindowsUpdateReport.ps1 -Last 100
#>
[CmdletBinding()]
param([ValidateRange(1,10000)][int]$Last = 50)
$ErrorActionPreference = 'Stop'
$session = New-Object -ComObject Microsoft.Update.Session
$searcher = $session.CreateUpdateSearcher()
$count = [math]::Min($Last, [int]$searcher.GetTotalHistoryCount())
if (!$count) { return }
$results = 'NotStarted','InProgress','Succeeded','SucceededWithErrors','Failed','Aborted'
foreach ($item in $searcher.QueryHistory(0,$count)) {
    [pscustomobject]@{
        Computer = $env:COMPUTERNAME
        Date = $item.Date
        Title = $item.Title
        Operation = switch ([int]$item.Operation) {
            1 { 'Install' }
            2 { 'Uninstall' }
            default { 'Unknown' }
        }
        Result = $results[[int]$item.ResultCode]
        HResult = '0x{0:X8}' -f [int]$item.HResult
    }
}
