$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'

  url64bit       = 'https://github.com/grapedjuice/aeri/releases/download/v0.5.1/aeri-setup-0.5.1.exe'
  checksum64     = '29b9b3afecc8ec797271e02cf49c84da79cf8a7d697dafd6d112218fce186d74'
  checksumType64 = 'sha256'

  softwareName   = 'Aeri *'

  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
