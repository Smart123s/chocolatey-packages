$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'

  url64bit       = 'https://github.com/grapedjuice/ytm-rs/releases/download/v0.4.2/ytm-rs-setup-0.4.2.exe'
  checksum64     = '4daf3b0707392ed5db87e8fda0cfa52db0fd8d667a08a6a7abe845aec9517edb'
  checksumType64 = 'sha256'

  softwareName   = 'ytm-rs *'

  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
