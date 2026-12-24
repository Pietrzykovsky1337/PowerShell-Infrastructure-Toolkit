#Requires -Version 5.1
<# 
.SYNOPSIS
Review enabled accounts in a selected OU with stale or missing logon timestamps.
.EXAMPLE
.\Get-ADInactiveUsers.ps1 -SearchBase 'OU=Lab,DC=example,DC=test' -Days 90
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$SearchBase,
    [ValidateRange(1,36500)][int]$Days = 90,
    [string]$Server
)
$ErrorActionPreference = 'Stop'
$cutoff = (Get-Date).AddDays(-$Days)
$options = @{ SearchBase = $SearchBase; Properties = 'LastLogonDate','whenCreated' }
if ($Server) { $options.Server = $Server }
Get-ADUser @options -Filter 'Enabled -eq $true' | ForEach-Object {
    if (($_.LastLogonDate -and $_.LastLogonDate -lt $cutoff) -or
        (!$_.LastLogonDate -and $_.whenCreated -and $_.whenCreated -lt $cutoff)) {
        [pscustomobject]@{
            SamAccountName = $_.SamAccountName
            Created = $_.whenCreated
            LastLogonApprox = $_.LastLogonDate
            Reason = if ($_.LastLogonDate) { 'StaleTimestamp' } else { 'NoTimestamp' }
            Cutoff = $cutoff
        }
    }
}
