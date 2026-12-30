$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  fileType      = 'EXE'
  url64         = 'https://cdn.geekbench.com/GeekbenchAI-1.9.0-WindowsSetup.exe'

  softwareName  = 'Geekbench AI'

  checksum64    = '50cfa59578b1a87cba49fceaa0a2e3cf240dbcfc4b4f3804f664a227f14f7dd2'
  checksumType  = 'sha256'

  silentArgs    = '/S'
  validExitCodes= @(0, 3010, 1641)

}

Install-ChocolateyPackage @packageArgs
