$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'

  url64bit       = 'https://github.com/grapedjuice/aeri/releases/download/v0.5.2/aeri-setup-0.5.2.exe'
  checksum64     = '79dbfe6f623d816d2b89fa3e2f3c02621e4cd41c39798e88b51b200c15819cdb'
  checksumType64 = 'sha256'

  softwareName   = 'Aeri *'

  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
