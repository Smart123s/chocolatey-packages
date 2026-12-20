$ErrorActionPreference = 'Stop'

if (![Environment]::Is64BitOperatingSystem) {
    throw 'Composer Bridge requires 64-bit Windows (x64).'
}

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$targetPath = Join-Path $toolsDir 'composer-bridge.exe'
$packageParameters = Get-PackageParameters

if (!(Test-Path -LiteralPath $targetPath -PathType Leaf)) {
    throw "Expected composer-bridge.exe at '$targetPath'."
}

# Mark as GUI executable so the Chocolatey shim does not open a console window.
New-Item -Path ($targetPath + '.gui') -ItemType File -Force | Out-Null

# Use Windows known folders so redirected desktops are handled correctly.
if (-not $packageParameters.NoStartMenuShortcut) {
    $programsPath = [Environment]::GetFolderPath('CommonPrograms')
    if ([string]::IsNullOrWhiteSpace($programsPath)) {
        Write-Warning 'The all-users Start Menu folder is unavailable; skipping its shortcut.'
    } else {
        Install-ChocolateyShortcut `
            -ShortcutFilePath (Join-Path $programsPath 'Composer Bridge.lnk') `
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
            -ShortcutFilePath (Join-Path $desktopPath 'Composer Bridge.lnk') `
            -TargetPath $targetPath `
            -WorkingDirectory $toolsDir
    }
}
