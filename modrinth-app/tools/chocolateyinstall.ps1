$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  fileType      = 'EXE'
  url64         = 'https://launcher-files.modrinth.com/versions/0.25.1/windows/Modrinth%20App_0.25.1_x64-setup.exe'

  softwareName  = 'Modrinth App'

  checksum64    = '40314cfb14dc39217ced85c0bb8b4fc0f96503365907c4a21b4cf84e203482c5'
  checksumType  = 'sha256'

  silentArgs    = '/S'
  validExitCodes= @(0, 3010, 1641)

}

Install-ChocolateyPackage @packageArgs
