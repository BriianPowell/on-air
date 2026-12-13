param(
    [string]$BinarySource = "",
    [string]$ConfigSource = "",
    [string]$InstallDir = "$env:ProgramFiles\on-air",
    [string]$TaskName = "on-air-agent",
    [switch]$Start
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Assert-Admin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)

    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw "Run this script from an elevated PowerShell window (Run as Administrator)."
    }
}

function Resolve-ExistingPath {
    param(
        [string]$ProvidedPath,
        [string[]]$CandidatePaths,
        [string]$Description
    )

    if ($ProvidedPath) {
        if (Test-Path -LiteralPath $ProvidedPath) {
            return (Resolve-Path -LiteralPath $ProvidedPath).Path
        }

        throw "$Description not found: $ProvidedPath"
    }

    foreach ($candidate in $CandidatePaths) {
        if (Test-Path -LiteralPath $candidate) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }

    throw "$Description not found. Pass it explicitly, for example: -BinarySource C:\Users\$env:USERNAME\Downloads\on-air-agent-windows-amd64.exe"
}

Assert-Admin

$scriptDir = Split-Path -Parent $PSCommandPath
$agentDir = Resolve-Path -LiteralPath (Join-Path $scriptDir "..\..")
$configDestDir = Join-Path $env:USERPROFILE ".config\on-air"
$configDest = Join-Path $configDestDir "config.yaml"
$installExe = Join-Path $InstallDir "on-air-agent.exe"

$resolvedBinary = Resolve-ExistingPath `
    -ProvidedPath $BinarySource `
    -CandidatePaths @(
        (Join-Path $scriptDir "on-air-agent.exe"),
        (Join-Path $scriptDir "on-air-agent-windows-amd64.exe"),
        (Join-Path $agentDir "on-air-agent.exe"),
        (Join-Path $agentDir "on-air-agent-windows-amd64.exe"),
        (Join-Path (Get-Location) "on-air-agent.exe"),
        (Join-Path (Get-Location) "on-air-agent-windows-amd64.exe")
    ) `
    -Description "on-air Windows agent binary"

$resolvedConfig = Resolve-ExistingPath `
    -ProvidedPath $ConfigSource `
    -CandidatePaths @(
        (Join-Path $agentDir "config.yaml"),
        (Join-Path $scriptDir "config.yaml"),
        (Join-Path (Get-Location) "config.yaml")
    ) `
    -Description "Lauren on-air config"

New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
New-Item -ItemType Directory -Path $configDestDir -Force | Out-Null

Copy-Item -LiteralPath $resolvedBinary -Destination $installExe -Force
Copy-Item -LiteralPath $resolvedConfig -Destination $configDest -Force

$action = New-ScheduledTaskAction `
    -Execute $installExe `
    -Argument "-config `"$configDest`"" `
    -WorkingDirectory $InstallDir

$trigger = New-ScheduledTaskTrigger -AtLogOn

$principal = New-ScheduledTaskPrincipal `
    -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) `
    -LogonType Interactive `
    -RunLevel Limited

$settings = New-ScheduledTaskSettingsSet `
    -MultipleInstances IgnoreNew `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -RestartCount 3 `
    -RestartInterval (New-TimeSpan -Minutes 1) `
    -ExecutionTimeLimit (New-TimeSpan -Seconds 0)

Register-ScheduledTask `
    -TaskName $TaskName `
    -Action $action `
    -Trigger $trigger `
    -Principal $principal `
    -Settings $settings `
    -Force | Out-Null

if ($Start) {
    Start-ScheduledTask -TaskName $TaskName
}

Write-Host "Installed on-air agent:"
Write-Host "  Binary: $installExe"
Write-Host "  Config: $configDest"
Write-Host "  Task:   Task Scheduler Library\$TaskName"

if (-not $Start) {
    Write-Host ""
    Write-Host "Start it now with:"
    Write-Host "  Start-ScheduledTask -TaskName `"$TaskName`""
}
