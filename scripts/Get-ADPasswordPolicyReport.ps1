#Requires -Version 5.1
<#
.SYNOPSIS
Compare default domain password policy and fine-grained password policies.
.EXAMPLE
.\Get-ADPasswordPolicyReport.ps1 -Server dc01.example.test
#>
[CmdletBinding()]
param([string]$Server)
$ErrorActionPreference = 'Stop'
$options = @{}
if ($Server) { $options.Server = $Server }
$default = Get-ADDefaultDomainPasswordPolicy @options
$additional = @(Get-ADFineGrainedPasswordPolicy -Filter * @options)
foreach ($p in (@($default) + $additional)) {
    [pscustomobject]@{
        Policy = if ($p -eq $default) { 'Domain default' } else { $p.Name }
        DistinguishedName = $p.DistinguishedName
        Precedence = $p.Precedence
        MinimumLength = $p.MinPasswordLength
        Complexity = $p.ComplexityEnabled
        History = $p.PasswordHistoryCount
        MinimumAgeDays = $p.MinPasswordAge.TotalDays
        MaximumAgeDays = $p.MaxPasswordAge.TotalDays
        LockoutThreshold = $p.LockoutThreshold
        LockoutMinutes = $p.LockoutDuration.TotalMinutes
        ObservationMinutes = $p.LockoutObservationWindow.TotalMinutes
        ReversibleEncryption = $p.ReversibleEncryptionEnabled
    }
}
