$ErrorActionPreference = 'Stop'

$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64bit       = 'https://github.com/grapedjuice/ytm-rs/releases/download/v0.5.0/ytm-rs-portable-0.5.0.zip'
  checksum64     = '9ac63227bf825c00cb94b533728b886d46fc8c1b92b03f6175f8f7836b54b920'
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
