$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  fileType      = 'EXE'
  url64         = 'https://launcher-files.modrinth.com/versions/0.23.6/windows/Modrinth%20App_0.23.6_x64-setup.exe'

  softwareName  = 'Modrinth App'

  checksum64    = 'c0ff1c6b962a62e4ba689350cc9bfb50eec97cc2739727760eb4bd4b3f4a748d'
  checksumType  = 'sha256'

  silentArgs    = '/S'
  validExitCodes= @(0, 3010, 1641)

}

Install-ChocolateyPackage @packageArgs
