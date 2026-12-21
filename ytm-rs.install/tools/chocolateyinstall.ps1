$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'

  url64bit       = 'https://github.com/grapedjuice/ytm-rs/releases/download/v0.5.0/ytm-rs-setup-0.5.0.exe'
  checksum64     = '582bad3f3d26e48c3a4358b416873d5e4de4cdbbb02411455b84c8902457009d'
  checksumType64 = 'sha256'

  softwareName   = 'ytm-rs *'

  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
