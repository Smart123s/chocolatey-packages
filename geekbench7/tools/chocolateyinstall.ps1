$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  fileType      = 'EXE'
  url64         = 'https://cdn.geekbench.com/Geekbench-7.1.1-WindowsSetup.exe'

  softwareName  = 'Geekbench 7'

  checksum64    = '3575adf607fd3095077ee61e86581159cf8772ac7503ee76a88088b4ef29ef84'
  checksumType  = 'sha256'

  silentArgs    = '/S'
  validExitCodes= @(0, 3010, 1641)

}

Install-ChocolateyPackage @packageArgs
