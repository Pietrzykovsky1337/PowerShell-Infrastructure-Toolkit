#Requires -Version 5.1
<#
.SYNOPSIS
List VHD and VHDX file lengths below a profile folder without mounting disks.
.EXAMPLE
.\Get-FSLogixReport.ps1 -Path 'D:\Profiles' -MinGiB 5
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Path,
    [ValidateRange(0,1048576)][double]$MinGiB = 0
)
$ErrorActionPreference = 'Stop'
if (!(Test-Path -LiteralPath $Path -PathType Container)) { throw "Folder not found: $Path" }
Get-ChildItem -LiteralPath $Path -Recurse -File -Force |
    Where-Object { $_.Extension -in '.vhd','.vhdx' -and $_.Length -ge ($MinGiB * 1GB) } |
    Sort-Object Length -Descending | ForEach-Object {
        [pscustomobject]@{
            File = $_.FullName
            SizeBytes = $_.Length
            SizeGiB = [math]::Round($_.Length / 1GB, 3)
            LastWriteUtc = $_.LastWriteTimeUtc
        }
    }
