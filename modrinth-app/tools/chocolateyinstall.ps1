$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  fileType      = 'EXE'
  url64         = 'https://launcher-files.modrinth.com/versions/0.24.0/windows/Modrinth%20App_0.24.0_x64-setup.exe'

  softwareName  = 'Modrinth App'

  checksum64    = '5807382373ae0dd6fe112c75e46127d93229dd321c806fcea59ddaefe46055d7'
  checksumType  = 'sha256'

  silentArgs    = '/S'
  validExitCodes= @(0, 3010, 1641)

}

Install-ChocolateyPackage @packageArgs
