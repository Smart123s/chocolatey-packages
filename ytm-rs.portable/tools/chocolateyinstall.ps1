$ErrorActionPreference = 'Stop'

$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64bit       = 'https://github.com/grapedjuice/ytm-rs/releases/download/v0.4.1/ytm-rs-portable-0.4.1.zip'
  checksum64     = 'd9037360a31173259c5f64288aeef622b579d9f9fa2dc930a5b1ecdb55d830b2'
  checksumType64 = 'sha256'
  UnzipLocation  = $toolsDir
}

Install-ChocolateyZipPackage @packageArgs

$targetPath = Join-Path $toolsDir 'ytm-rs.exe'

$progsFolder = [environment]::GetFolderPath('Programs')
if (Test-ProcessAdminRights) {
  $progsFolder = Join-Path ([environment]::GetFolderPath('CommonApplicationData')) 'Microsoft\Windows\Start Menu\Programs'
}

Install-ChocolateyShortcut -ShortcutFilePath (Join-Path $progsFolder 'ytm-rs.lnk') -TargetPath $targetPath
