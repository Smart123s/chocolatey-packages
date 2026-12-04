$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'

  url64bit       = 'https://github.com/grapedjuice/ytm-rs/releases/download/v0.4.1/ytm-rs-setup-0.4.1.exe'
  checksum64     = '382085615cb47c4024e6c5901e743e1fd26c3fdd91b12f17120be0079f8c5767'
  checksumType64 = 'sha256'

  softwareName   = 'ytm-rs *'

  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
