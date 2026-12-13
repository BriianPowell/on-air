param(
    [string]$TaskName = "on-air-agent",
    [string]$ExePath = "$env:ProgramFiles\on-air\on-air-agent.exe",
    [string]$ConfigPath = "$env:USERPROFILE\.config\on-air\config.yaml",
    [switch]$Start
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $ExePath)) {
    throw "Agent binary not found: $ExePath"
}

if (-not (Test-Path -LiteralPath $ConfigPath)) {
    throw "Config not found: $ConfigPath"
}

$currentUser = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$xmlPath = Join-Path $env:TEMP "$TaskName.xml"

$escapedUser = [Security.SecurityElement]::Escape($currentUser)
$escapedExePath = [Security.SecurityElement]::Escape($ExePath)
$escapedConfigPath = [Security.SecurityElement]::Escape($ConfigPath)
$escapedWorkingDirectory = [Security.SecurityElement]::Escape((Split-Path -Parent $ExePath))

$taskXml = @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.4" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo>
    <Description>Publish mic/camera on-air status to MQTT</Description>
  </RegistrationInfo>
  <Triggers>
    <LogonTrigger>
      <Enabled>true</Enabled>
    </LogonTrigger>
  </Triggers>
  <Principals>
    <Principal id="Author">
      <UserId>$escapedUser</UserId>
      <LogonType>InteractiveToken</LogonType>
      <RunLevel>LeastPrivilege</RunLevel>
    </Principal>
  </Principals>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <AllowHardTerminate>true</AllowHardTerminate>
    <StartWhenAvailable>true</StartWhenAvailable>
    <RunOnlyIfNetworkAvailable>false</RunOnlyIfNetworkAvailable>
    <RestartOnFailure>
      <Interval>PT1M</Interval>
      <Count>3</Count>
    </RestartOnFailure>
    <AllowStartOnDemand>true</AllowStartOnDemand>
    <Enabled>true</Enabled>
    <Hidden>false</Hidden>
    <ExecutionTimeLimit>PT0S</ExecutionTimeLimit>
  </Settings>
  <Actions Context="Author">
    <Exec>
      <Command>$escapedExePath</Command>
      <Arguments>-config "$escapedConfigPath"</Arguments>
      <WorkingDirectory>$escapedWorkingDirectory</WorkingDirectory>
    </Exec>
  </Actions>
</Task>
"@

Set-Content -LiteralPath $xmlPath -Value $taskXml -Encoding Unicode

& schtasks.exe /Create /TN $TaskName /XML $xmlPath /F

if ($LASTEXITCODE -ne 0) {
    throw "schtasks failed with exit code $LASTEXITCODE"
}

if ($Start) {
    & schtasks.exe /Run /TN $TaskName

    if ($LASTEXITCODE -ne 0) {
        throw "schtasks run failed with exit code $LASTEXITCODE"
    }
}

Write-Host "Registered scheduled task: Task Scheduler Library\$TaskName"
Write-Host "User:   $currentUser"
Write-Host "Binary: $ExePath"
Write-Host "Config: $ConfigPath"
