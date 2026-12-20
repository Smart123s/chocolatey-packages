# Nuspec & PowerShell Script Reference

## 1. `.nuspec` Template and Guidelines

```xml
<?xml version="1.0" encoding="utf-8"?>
<package xmlns="http://schemas.microsoft.com/packaging/2015/06/nuspec.xsd">
  <metadata>
    <id>package-id</id>
    <version>1.0.0</version>
    <title>Human Readable Title</title>
    <authors>Upstream Author</authors>
    <owners>Smart123s</owners>
    <projectUrl>https://example.com</projectUrl>
    <iconUrl>https://cdn.jsdelivr.net/gh/Smart123s/chocolatey-packages@COMMIT_SHA/icons/package-id.png</iconUrl>
    <copyright>Copyright (c) 2026 Upstream Author</copyright>
    <licenseUrl>https://github.com/owner/repo/blob/main/LICENSE</licenseUrl>
    <requireLicenseAcceptance>false</requireLicenseAcceptance>
    <projectSourceUrl>https://github.com/owner/repo</projectSourceUrl>
    <docsUrl>https://github.com/owner/repo/blob/main/README.md</docsUrl>
    <bugTrackerUrl>https://github.com/owner/repo/issues</bugTrackerUrl>
    <packageSourceUrl>https://github.com/Smart123s/chocolatey-packages/tree/master/package-id</packageSourceUrl>
    <releaseNotes>https://github.com/owner/repo/releases</releaseNotes>
    <tags>package-id keyword1 keyword2</tags>
    <summary>Short one-line summary of the software.</summary>
    <description><![CDATA[Detailed markdown description of the software.

### Package parameters

- `/NoDesktopShortcut` - Do not create a desktop shortcut.
- `/NoStartMenuShortcut` - Do not create a Start Menu shortcut.

Example: `choco install package-id --params="'/NoDesktopShortcut /NoStartMenuShortcut'"`

### Package updates

New versions of this package are published automatically via the `update.ps1` script (viewable in the package source on GitHub).]]></description>
  </metadata>
  <files>
    <file src="tools/**" target="tools" />
  </files>
</package>
```

### Field Checklist
- **`<id>`**: Lowercase, hyphen-separated. Suffix `.install` or `.portable` when splitting variants.
- **`<version>`**: NuGet/Chocolatey version (`major.minor.patch[.revision]`). Strip leading zeros from segments (`$version -replace '(?<=\.|\b)0+(?=\d)', ''`).
- **`<title>`**: Clean display name; append ` (Install)` or ` (Portable)` for split packages.
- **`<owners>`**: Always `Smart123s`.
- **`<iconUrl>`**: Always a jsDelivr **commit SHA** permalink (`@<40-char-sha>`), never `@main` or `@master`.
- **`<packageSourceUrl>`**: `https://github.com/Smart123s/chocolatey-packages/tree/master/<id>`.
- **`<tags>`**: Space-separated lowercase keywords (no commas). Include `portable` on portable packages.
- **`<description>`**: Wrap in `<![CDATA[...]]>` when using backticks, XML-sensitive characters, or markdown blocks. Always include the `Package updates` section referencing `update.ps1`.
- **`<dependencies>`**: For metapackages, pin the `.install` package to the exact version:
  ```xml
  <dependencies>
    <dependency id="package-id.install" version="[1.0.0]" />
  </dependencies>
  ```

---

## 2. `tools/VERIFICATION.txt` (Self-Contained Packages)

Required whenever binaries or archives are embedded in the `.nupkg`. Pair with `tools/LICENSE.txt`.

```text
VERIFICATION
Verification is intended to assist the Chocolatey moderators and community
in verifying that this package's contents are trustworthy.

AppName (Windows x64):
Download: https://github.com/owner/repo/releases/download/v1.0.0/AppName-1.0.0-win-x64.zip
sha256: 0000000000000000000000000000000000000000000000000000000000000000

Use Get-FileHash -Algorithm SHA256 to verify the embedded package-id.zip archive.
The archive is embedded in the Chocolatey package; installation extracts it locally without downloading.
```

Update `Download:` and `sha256:` automatically in `au_SearchReplace`:
```powershell
function global:au_SearchReplace {
    @{
        '.\tools\VERIFICATION.txt' = @{
            '(?i)(Download:).*' = "`${1} $($Latest.URL64)"
            '(?i)(sha256:).*'   = "`${1} $($Latest.Checksum64)"
        }
    }
}
```

---

## 3. Shim Ignore & `.gui` Marker

When extracting a zip that contains multiple `.exe` files (helpers, drivers, bundled runtimes, Chromium helpers), ignore everything except the primary executable:

```powershell
# Only expose AppName.exe on PATH as a GUI shim; ignore helper/driver executables.
$executables = @(Get-ChildItem -LiteralPath $toolsDir -Filter '*.exe' -Recurse -File)
foreach ($executable in $executables) {
    if ($executable.FullName -ne $targetPath) {
        New-Item -Path ($executable.FullName + '.ignore') -ItemType File -Force | Out-Null
    }
}
# Add .gui for GUI applications so the shim does not open a console window:
New-Item -Path ($targetPath + '.gui') -ItemType File -Force | Out-Null
```

---

## 4. Shortcuts (Start Menu & Desktop)

Preferred pattern (handles redirected OneDrive/known folders and standard package parameters):

### In `tools/chocolateyinstall.ps1`
```powershell
$packageParameters = Get-PackageParameters

# Use Windows known folders so redirected desktops are handled correctly.
if (-not $packageParameters.NoStartMenuShortcut) {
    $programsPath = [Environment]::GetFolderPath('CommonPrograms')
    if ([string]::IsNullOrWhiteSpace($programsPath)) {
        Write-Warning 'The all-users Start Menu folder is unavailable; skipping its shortcut.'
    } else {
        Install-ChocolateyShortcut `
            -ShortcutFilePath (Join-Path $programsPath 'App Name.lnk') `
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
            -ShortcutFilePath (Join-Path $desktopPath 'App Name.lnk') `
            -TargetPath $targetPath `
            -WorkingDirectory $toolsDir
    }
}
```

### In `tools/chocolateyuninstall.ps1` (for shortcut & extra system cleanup)
Include any additional cleanup needed outside `tools/` (e.g., registry/auto-start keys, external extracted files, services, or scheduled tasks):
```powershell
$ErrorActionPreference = 'Stop'

$shortcutFolders = @(
    [Environment]::GetFolderPath('CommonPrograms')
    [Environment]::GetFolderPath('DesktopDirectory')
)

foreach ($folder in $shortcutFolders) {
    if (-not [string]::IsNullOrWhiteSpace($folder)) {
        $shortcutPath = Join-Path $folder 'App Name.lnk'
        if (Test-Path -LiteralPath $shortcutPath -PathType Leaf) {
            Remove-Item -LiteralPath $shortcutPath -Force
        }
    }
}

# Example: remove auto-start registry entry if install created one (see turnoffxboxcontroller)
# $regPath = 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'
# Remove-ItemProperty -Path $regPath -Name $env:ChocolateyPackageName -ErrorAction SilentlyContinue
```

---

## 5. Official-Template Uninstall (Remote Installers)

### Common Silent Flags
- **Inno Setup**: `/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-`
- **NSIS**: `/S` (and on uninstall, append ` _?=$installDir` so the uninstaller runs synchronously without copying itself to `%TEMP%`)
- **MSI**: `/qn /norestart`

### Standard `tools/chocolateyuninstall.ps1` (EXE)
```powershell
$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  softwareName   = 'App Name *'
  fileType       = 'EXE'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0, 3010, 1605, 1614, 1641)
}

[array]$key = Get-UninstallRegistryKey -SoftwareName $packageArgs['softwareName']

if ($key.Count -eq 1) {
  $key | ForEach-Object {
    $uninstallString = $_.UninstallString

    if ($uninstallString -match '(?i)^"([^"]+)"') {
      $uninstallerPath = $matches[1]
    } elseif ($uninstallString -match '(?i)^(.+\.exe)') {
      $uninstallerPath = $matches[1]
    } else {
      $uninstallerPath = $uninstallString -replace '"', ''
    }

    $packageArgs['file'] = $uninstallerPath
    # For NSIS installers, uncomment the next two lines:
    # $installDir = Split-Path -Parent $uninstallerPath
    # $packageArgs['silentArgs'] += " _?=$installDir"

    Uninstall-ChocolateyPackage @packageArgs
  }
} elseif ($key.Count -eq 0) {
  Write-Warning "$($packageArgs['packageName']) has already been uninstalled by other means."
} else {
  Write-Warning "Multiple matches found for $($packageArgs['softwareName']). No programs will be uninstalled to prevent accidental data loss."
}
```

### MSI Uninstall Handling
When `fileType = 'MSI'`, extract the product code from `$_.PSChildName`:
```powershell
if ($packageArgs['fileType'] -eq 'MSI') {
  $packageArgs['silentArgs'] = "$($_.PSChildName) $($packageArgs['silentArgs'])"
  $packageArgs['file'] = ''
}
```
