$ErrorActionPreference = 'Stop'

$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64bit       = 'https://github.com/grapedjuice/aeri/releases/download/v0.5.1/aeri-portable-0.5.1.zip'
  checksum64     = '9aa54cd03bb0f10e485f968a8d9fca76cffbf9e05e09015818c5bbad04a2de20'
  checksumType64 = 'sha256'
  UnzipLocation  = $toolsDir
}

Install-ChocolateyZipPackage @packageArgs

$targetPath = Join-Path $toolsDir 'ytm-rs.exe'

$progsFolder = [environment]::GetFolderPath('Programs')
if (Test-ProcessAdminRights) {
  $progsFolder = Join-Path ([environment]::GetFolderPath('CommonApplicationData')) 'Microsoft\Windows\Start Menu\Programs'
}

Install-ChocolateyShortcut -ShortcutFilePath (Join-Path $progsFolder 'Aeri.lnk') -TargetPath $targetPath
