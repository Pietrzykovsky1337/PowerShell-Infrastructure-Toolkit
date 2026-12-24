# PowerShell Infrastructure Toolkit

Ten standalone reporting scripts for Windows infrastructure administrators. Run from the repository root in **Windows PowerShell 5.1** on the relevant Windows host. No shared module or installer is needed. Use an account with read access to the selected data. The scripts do not change configuration, mount disks, install updates or disconnect sessions.

## Quick start

```powershell
.\scripts\Get-ServerInventory.ps1 | Format-List
.\scripts\Get-DiskCapacityReport.ps1 | Format-Table -AutoSize
Get-Help .\scripts\Get-SMBPermissions.ps1 -Examples
```

All reports return PowerShell objects. Export before formatting. Keep real reports outside the repository. Review any error before relying on output, since a stopped command may have returned partial results.

```powershell
$report = .\scripts\Get-DiskCapacityReport.ps1 -WarningPercent 25 -CriticalPercent 10
$report | Export-Csv -Path "$env:TEMP\capacity.csv" -NoTypeInformation -Encoding UTF8 -UseCulture
$report | Where-Object Status -ne 'OK' | Format-Table
```

## Script reference

Run each example separately. Replace lab names, paths and parameters with values for your environment.

| Script | Requirement and interpretation |
|---|---|
| Get-ADInactiveUsers | ActiveDirectory (RSAT). Enabled users in the specified OU subtree. LastLogonDate is approximate. NoTimestamp means the attribute is missing on an older account. Verify independently before acting. |
| Get-ADPasswordPolicyReport | ActiveDirectory. Domain default plus all readable fine-grained policies. Does not resolve the effective policy for a particular user. |
| Get-ExpiredCertificates | Windows certificate provider. Default is LocalMachine/My, including the next 30 days. Use zero for expired only. |
| Get-ServerInventory | Local CIM. Memory in GiB and uptime in days. |
| Get-SMBPermissions | SmbShare on the file server. Share and root folder rules shown separately. No group expansion or effective access calculation. |
| Get-FSLogixReport | Readable profile directory. Recursive file lengths, including any unrelated VHD/VHDX files in that folder. No guest filesystem usage or session detection. |
| Get-WindowsUpdateReport | Local Windows Update Agent COM history. Includes unsuccessful installs and removals. Does not check for missing patches. |
| Get-HyperVHealth | Hyper-V PowerShell module on the host. VM state and checkpoints, not cluster validation. |
| Get-RDSSessions | RemoteDesktop module and access to a deployment broker. Not intended for standalone RDP servers. |
| Get-DiskCapacityReport | Local CIM fixed logical disks with drive letters. No mount-point-only volumes or CSV capacity. Thresholds are inclusive. |

```powershell
.\scripts\Get-ADInactiveUsers.ps1 -SearchBase 'OU=Lab,DC=example,DC=test' -Days 90
.\scripts\Get-ADPasswordPolicyReport.ps1 -Server dc01.example.test
.\scripts\Get-ExpiredCertificates.ps1 -DaysAhead 60
.\scripts\Get-ServerInventory.ps1
.\scripts\Get-SMBPermissions.ps1 -Name Data
.\scripts\Get-FSLogixReport.ps1 -Path '\\fs01\Profiles$' -MinGiB 5
.\scripts\Get-WindowsUpdateReport.ps1 -Last 100
.\scripts\Get-HyperVHealth.ps1 -CheckpointDays 7
.\scripts\Get-RDSSessions.ps1 -ConnectionBroker broker.example.test -CollectionName Desktop
.\scripts\Get-DiskCapacityReport.ps1 -WarningPercent 20 -CriticalPercent 10
```

## Offline checks

Run in a new PowerShell 7.4+ process. No admin permissions, Pester or network required.

```powershell
pwsh -NoProfile -File ./tests/Test-Toolkit.ps1
```

The tests parse all scripts and exercise sample inputs with command doubles and temporary files. They do not verify Windows module bindings, permissions or production behavior. Validate against a non-production Windows environment before operational use.
