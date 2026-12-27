$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  fileType      = 'MSI'
  url           = 'https://github.com/webosbrew/dev-manager-desktop/releases/download/v1.99.22/webOS.Dev.Manager_1.99.22_x86_en-US.msi'
  url64         = 'https://github.com/webosbrew/dev-manager-desktop/releases/download/v1.99.22/webOS.Dev.Manager_1.99.22_x64_en-US.msi'

  softwareName  = 'webOS Dev Manager'

  checksum      = 'd1975e3999f5032ca95e7416ff20ce0a4192d1b108b6f9257d99d2344a156d3c'
  checksum64    = '78cf934fc6f947b06cbcfc75ea71525a056b5cb4db708f562411f11af555980a'
  checksumType  = 'sha256'

  silentArgs    = '/quiet'
  validExitCodes= @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
