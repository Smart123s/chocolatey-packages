$ErrorActionPreference = 'Stop'

$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64bit       = 'https://github.com/grapedjuice/ytm-rs/releases/download/v0.4.2/ytm-rs-portable-0.4.2.zip'
  checksum64     = '8eca0f4ac69e5043d0b4a45bdd4d66855c3c130afea1d5b8e694d2e0c6d61760'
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
