#Requires -Version 5.1
<#
.SYNOPSIS
Report Remote Desktop Services sessions through the connection broker.
.EXAMPLE
.\Get-RDSSessions.ps1 -ConnectionBroker broker.example.test -CollectionName Desktop
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$ConnectionBroker,
    [string]$CollectionName
)
$ErrorActionPreference = 'Stop'
$options = @{ ConnectionBroker = $ConnectionBroker }
if ($CollectionName) { $options.CollectionName = $CollectionName }
Get-RDUserSession @options | Select-Object CollectionName,HostServer,DomainName,
    UserName,UnifiedSessionId,SessionState,CreateTime,DisconnectTime
