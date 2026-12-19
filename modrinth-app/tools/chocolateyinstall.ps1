$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  fileType      = 'EXE'
  url64         = 'https://launcher-files.modrinth.com/versions/0.25.0/windows/Modrinth%20App_0.25.0_x64-setup.exe'

  softwareName  = 'Modrinth App'

  checksum64    = '3c679d1da030aa73b5c30e6063a5dfbfa7646e1f8a015e7a7da94afabea2faaf'
  checksumType  = 'sha256'

  silentArgs    = '/S'
  validExitCodes= @(0, 3010, 1641)

}

Install-ChocolateyPackage @packageArgs
