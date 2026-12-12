$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  fileType      = 'EXE'
  url64         = 'https://launcher-files.modrinth.com/versions/0.24.2/windows/Modrinth%20App_0.24.2_x64-setup.exe'

  softwareName  = 'Modrinth App'

  checksum64    = 'af0ac0c8c6f74923e60d0f16a1ffb61e125c4dd8aa9fd2e557349b6e0c0e5f1b'
  checksumType  = 'sha256'

  silentArgs    = '/S'
  validExitCodes= @(0, 3010, 1641)

}

Install-ChocolateyPackage @packageArgs
