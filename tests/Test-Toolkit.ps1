#Requires -Version 7.4
# Run in a fresh process. Only file fixtures and local command doubles are used.
$ErrorActionPreference = 'Stop'
$src = Join-Path (Split-Path $PSScriptRoot) scripts
function Assert-Result($ok,$label) {
    if (!$ok) { throw "FAILED: $label" }
    Write-Output "PASS: $label"
}
$files = @(Get-ChildItem -LiteralPath $src -Filter '*.ps1')
Assert-Result ($files.Count -eq 10) 'Ten scripts'
foreach ($file in $files) {
    $tokens = $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$errors)
    if ($errors) { throw ($errors | Out-String) }
}
function Get-CimInstance($ClassName,$Filter) {
    switch ($ClassName) {
        Win32_LogicalDisk { foreach ($n in 10,20,50,$null) { [pscustomobject]@{Size=100;FreeSpace=$n} } }
        Win32_ComputerSystem { [pscustomobject]@{TotalPhysicalMemory=8GB} }
        Win32_OperatingSystem { [pscustomobject]@{LastBootUpTime=(Get-Date).AddDays(-2)} }
    }
}
$d = & "$src/Get-DiskCapacityReport.ps1"
Assert-Result (($d.Status -join ',') -eq 'Critical,Warning,OK,Unknown') 'Capacity thresholds'
$failed = $false
try { & "$src/Get-DiskCapacityReport.ps1" -CriticalPercent 30 } catch { $failed = $true }
Assert-Result $failed 'Invalid threshold'
$s = & "$src/Get-ServerInventory.ps1"
Assert-Result ($s.MemoryGiB -eq 8 -and $s.UptimeDays -eq 2) 'Inventory units'
function Get-ADUser($Filter,$SearchBase,$Properties) {
    foreach ($n in 5,150) {
        [pscustomobject]@{LastLogonDate=(Get-Date).AddDays(-$n)}
        [pscustomobject]@{whenCreated=(Get-Date).AddDays(-$n)}
    }
}
$a = & "$src/Get-ADInactiveUsers.ps1" -SearchBase 'OU=Lab,DC=example,DC=test'
Assert-Result (($a.Reason -join ',') -eq 'StaleTimestamp,NoTimestamp') 'Stale and missing logons'
function Get-ADDefaultDomainPasswordPolicy { [pscustomobject]@{MinPasswordLength=16} }
function Get-ADFineGrainedPasswordPolicy($Filter) { [pscustomobject]@{Name='Lab';Precedence=3} }
$p = & "$src/Get-ADPasswordPolicyReport.ps1"
Assert-Result ($p[0].MinimumLength -eq 16 -and $p[1].Precedence -eq 3) 'Domain and fine-grained policy'
function Get-SmbShare { [pscustomobject]@{Name='Data';Path='D:\Data'} }
function Get-SmbShareAccess($Name) { [pscustomobject]@{AccessRight='Read'} }
function Get-Acl($LiteralPath) { [pscustomobject]@{Access=@([pscustomobject]@{FileSystemRights='Modify'})} }
$r = & "$src/Get-SMBPermissions.ps1" -Name Data
Assert-Result (($r.Rights -join ',') -eq 'Read,Modify') 'Separate ACL layers'
function Get-VM { foreach ($n in 'A','B') { [pscustomobject]@{Name=$n} } }
function Get-VMSnapshot($VM) { if ($VM.Name -eq 'A') { [pscustomobject]@{CreationTime=(Get-Date).AddDays(-10)} } }
$v = & "$src/Get-HyperVHealth.ps1"
Assert-Result ($v[0].OldCheckpoint -and !$v[1].OldCheckpoint) 'Checkpoint age'
function Get-RDUserSession($ConnectionBroker,$CollectionName) { [pscustomobject]@{CollectionName=$CollectionName} }
$r = & "$src/Get-RDSSessions.ps1" -ConnectionBroker broker.example.test -CollectionName Lab
Assert-Result ($r.CollectionName -eq 'Lab') 'RDS collection'
$folder = [IO.Directory]::CreateTempSubdirectory().FullName
try {
    foreach ($file in 'one.vhdx','two.VHD','skip.txt') { [IO.File]::WriteAllText((Join-Path $folder $file),'lab') }
    $f = & "$src/Get-FSLogixReport.ps1" -Path $folder
    Assert-Result ($f.Count -eq 2 -and $f[0].SizeBytes -eq 3) 'VHD file filtering'
} finally { Remove-Item -LiteralPath $folder -Recurse -Force }
function Get-ChildItem($LiteralPath) {
    foreach ($n in -5,5,50) { [pscustomobject]@{NotAfter=(Get-Date).AddDays($n)} }
}
$c = & "$src/Get-ExpiredCertificates.ps1"
Assert-Result (($c.Status -join ',') -eq 'Expired,Expiring') 'Expiry window'
function New-Object($ComObject) {
    $stub = [pscustomobject]@{}
    $stub | Add-Member ScriptMethod CreateUpdateSearcher { $this }
    $stub | Add-Member ScriptMethod GetTotalHistoryCount { 1 }
    $stub | Add-Member ScriptMethod QueryHistory { param($start,$count)
        if ($count -ne 1) { throw 'Bad history limit' }
        [pscustomobject]@{ResultCode=4;Operation=1;HResult=-1}
    }
    $stub
}
$u = & "$src/Get-WindowsUpdateReport.ps1"
Assert-Result ($u.Result -eq 'Failed' -and $u.HResult -eq '0xFFFFFFFF') 'Update history'
