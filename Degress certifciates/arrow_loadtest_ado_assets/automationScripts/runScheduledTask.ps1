param (
    [string]$hostsSet

)

$taskName = "\Hosts\$hostsSet"
$processInfo = New-Object System.Diagnostics.ProcessStartInfo

$processInfo.FileName = "SCHTASKS.EXE"
$processInfo.Arguments = "/RUN /TN $taskName"
$processInfo.Verb = "runas" 
$processInfo.UseShellExecute = $true

$process = [System.Diagnostics.Process]::Start($processInfo)
$process.WaitForExit()