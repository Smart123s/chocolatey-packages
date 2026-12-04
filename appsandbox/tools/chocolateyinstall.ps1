$ErrorActionPreference = 'Stop'

if (![Environment]::Is64BitOperatingSystem) {
    throw 'App Sandbox requires 64-bit Windows (x64).'
}

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$zipPath = Join-Path $toolsDir 'appsandbox.zip'
$packageParameters = Get-PackageParameters

$packageArgs = @{
    packageName    = $env:ChocolateyPackageName
    destination    = $toolsDir
    FileFullPath64 = $zipPath
}

Get-ChocolateyUnzip @packageArgs
Remove-Item -LiteralPath $zipPath -Force -ErrorAction SilentlyContinue

$targetPath = Join-Path $toolsDir 'AppSandbox.exe'
if (!(Test-Path -LiteralPath $targetPath -PathType Leaf)) {
    throw "Expected AppSandbox.exe at '$targetPath'."
}

# Only expose AppSandbox.exe on PATH as a GUI shim; ignore helper/driver/guest executables.
$executables = @(Get-ChildItem -LiteralPath $toolsDir -Filter '*.exe' -Recurse -File)
foreach ($executable in $executables) {
    if ($executable.FullName -ne $targetPath) {
        New-Item -Path ($executable.FullName + '.ignore') -ItemType File -Force | Out-Null
    }
}
New-Item -Path ($targetPath + '.gui') -ItemType File -Force | Out-Null

# Use Windows known folders so redirected desktops are handled correctly.
if (-not $packageParameters.NoStartMenuShortcut) {
    $programsPath = [Environment]::GetFolderPath('CommonPrograms')
    if ([string]::IsNullOrWhiteSpace($programsPath)) {
        Write-Warning 'The all-users Start Menu folder is unavailable; skipping its shortcut.'
    } else {
        Install-ChocolateyShortcut `
            -ShortcutFilePath (Join-Path $programsPath 'App Sandbox.lnk') `
            -TargetPath $targetPath `
            -WorkingDirectory $toolsDir
    }
}

if (-not $packageParameters.NoDesktopShortcut) {
    $desktopPath = [Environment]::GetFolderPath('DesktopDirectory')
    if ([string]::IsNullOrWhiteSpace($desktopPath)) {
        Write-Warning 'The current account has no desktop folder; skipping its shortcut.'
    } else {
        Install-ChocolateyShortcut `
            -ShortcutFilePath (Join-Path $desktopPath 'App Sandbox.lnk') `
            -TargetPath $targetPath `
            -WorkingDirectory $toolsDir
    }
}
