$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  fileType      = 'EXE'
  url64         = 'https://launcher-files.modrinth.com/versions/0.24.1/windows/Modrinth%20App_0.24.1_x64-setup.exe'

  softwareName  = 'Modrinth App'

  checksum64    = 'b3eb5591c6d5147c01bc02b16955b996b0bc75136a1012e188671099b546b65a'
  checksumType  = 'sha256'

  silentArgs    = '/S'
  validExitCodes= @(0, 3010, 1641)

}

Install-ChocolateyPackage @packageArgs
