$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  fileType      = 'EXE'
  url64         = 'https://cdn.geekbench.com/Geekbench-6.7.3-WindowsSetup.exe'

  softwareName  = 'Geekbench 6'

  checksum64    = '60ac067e2a9479138bd1d503e9b91c9b645684578814a7d38ff03994d7eb869d'
  checksumType  = 'sha256'

  silentArgs    = '/S'
  validExitCodes= @(0, 3010, 1641)

}

Install-ChocolateyPackage @packageArgs
