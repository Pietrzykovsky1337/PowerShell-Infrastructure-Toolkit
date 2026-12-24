#Requires -Version 5.1
<#
.SYNOPSIS
List separate SMB and file system ACL entries on one local share root.
.EXAMPLE
.\Get-SMBPermissions.ps1 -Name Data
#>
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Name)
$ErrorActionPreference = 'Stop'
$matchesFound = @(Get-SmbShare | Where-Object { $_.Name -eq $Name -and $_.Path })
if ($matchesFound.Count -ne 1) { throw 'Expected one local disk share with this exact name.' }
$share = $matchesFound[0]
$acl = Get-Acl -LiteralPath $share.Path
$rules = Get-SmbShareAccess -Name $share.Name
foreach ($r in $rules) {
    [pscustomobject]@{
        Share = $share.Name
        Path = $share.Path
        Layer = 'SMB'
        Identity = $r.AccountName
        Type = $r.AccessControlType
        Rights = $r.AccessRight
        Inherited = $null
    }
}
foreach ($r in $acl.Access) {
    [pscustomobject]@{
        Share = $share.Name
        Path = $share.Path
        Layer = 'FileSystem'
        Identity = $r.IdentityReference.Value
        Type = $r.AccessControlType
        Rights = $r.FileSystemRights
        Inherited = $r.IsInherited
    }
}
