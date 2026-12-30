# Read-only local checks. Run from elevated Windows PowerShell on the lab VM.
[CmdletBinding()]
param([string]$ExpectedHost = 'vm-endpoint-01')
$ErrorActionPreference = 'Stop'
if ($env:COMPUTERNAME -ne $ExpectedHost) {
    throw "Wrong host. Expected $ExpectedHost and found $env:COMPUTERNAME."
}
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Open an elevated Windows PowerShell session on the lab VM.'
}
Get-CimInstance Win32_OperatingSystem | Select-Object CSName, Caption, BuildNumber | Format-List
Get-Service Sense, WinDefend | Format-Table Name, Status, StartType
Get-MpComputerStatus | Select-Object AMRunningMode, RealTimeProtectionEnabled,
    BehaviorMonitorEnabled, IsTamperProtected, AntivirusSignatureAge, QuickScanAge | Format-List
Get-NetFirewallProfile -PolicyStore ActiveStore |
    Format-Table Name, Enabled, LogAllowed, LogBlocked, LogMaxSizeKilobytes
auditpol.exe /get /subcategory:"Process Creation"
$key = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit'
if (Test-Path $key) {
    Get-ItemProperty -Path $key | Select-Object ProcessCreationIncludeCmdLine_Enabled | Format-List
} else {
    Write-Output 'Command-line policy key absent'
}
