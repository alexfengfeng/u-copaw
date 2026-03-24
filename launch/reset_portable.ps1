param(
    [Parameter(Mandatory = $true)]
    [string]$PortableRoot
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$configDir = Join-Path $PortableRoot "config"
$dataDir = Join-Path $PortableRoot "data"
$logsDir = Join-Path $PortableRoot "logs"
$backupsDir = Join-Path $PortableRoot "backups"
$envFile = Join-Path $configDir ".env"
$secretDir = Join-Path $configDir ".secret"
$dataWorkDir = Join-Path $dataDir "copaw"
$buildTempDir = Join-Path $logsDir "build-temp"
$stopScript = Join-Path $PortableRoot "stop.bat"

Write-Host "[portable] Resetting CoPaw portable workspace..."
Write-Host "[portable] Stopping running service first..."

if (Test-Path $stopScript) {
    cmd /c $stopScript *> $null
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupRoot = Join-Path $backupsDir "reset-$stamp"
$backupConfig = Join-Path $backupRoot "config"
$backupData = Join-Path $backupRoot "data"
$backupLogs = Join-Path $backupRoot "logs"

New-Item -ItemType Directory -Force -Path $backupConfig, $backupData, $backupLogs | Out-Null

if (Test-Path $envFile) {
    Copy-Item -Force $envFile (Join-Path $backupConfig ".env")
}

if (Test-Path $secretDir) {
    Copy-Item -Recurse -Force $secretDir (Join-Path $backupConfig ".secret")
}

if (Test-Path $dataWorkDir) {
    Copy-Item -Recurse -Force $dataWorkDir (Join-Path $backupData "copaw")
}

if (Test-Path $logsDir) {
    Get-ChildItem -Force $logsDir | Where-Object { $_.Name -ne "build-temp" } | ForEach-Object {
        Copy-Item -Recurse -Force $_.FullName $backupLogs
    }
}

Write-Host "[portable] Backup created at: $backupRoot"

if (Test-Path $envFile) {
    Remove-Item -Force $envFile
}

if (Test-Path $secretDir) {
    Remove-Item -Recurse -Force $secretDir
}

if (Test-Path $dataWorkDir) {
    Remove-Item -Recurse -Force $dataWorkDir
}

if (Test-Path $logsDir) {
    Get-ChildItem -Force $logsDir | Where-Object { $_.Name -ne "build-temp" } | Remove-Item -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $secretDir, $dataWorkDir, $buildTempDir | Out-Null
Set-Content -Path (Join-Path $dataDir ".gitkeep") -Value ""
Set-Content -Path (Join-Path $logsDir ".gitkeep") -Value ""

Write-Host "[portable] Portable workspace reset complete."
Write-Host "[portable] Next start will recreate config\.env from config\.env.template."
