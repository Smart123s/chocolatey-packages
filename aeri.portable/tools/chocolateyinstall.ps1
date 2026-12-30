$ErrorActionPreference = 'Stop'

$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64bit       = 'https://github.com/grapedjuice/aeri/releases/download/v0.5.2/aeri-portable-0.5.2.zip'
  checksum64     = 'b61e915754b73b7f1b822097f9da115d7c90c0b041528e7816ee424231a7a1dd'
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
