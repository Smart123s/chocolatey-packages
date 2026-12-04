$ErrorActionPreference = 'Stop'

$progsFolder = [environment]::GetFolderPath('Programs')
if (Test-ProcessAdminRights) {
  $progsFolder = Join-Path ([environment]::GetFolderPath('CommonApplicationData')) 'Microsoft\Windows\Start Menu\Programs'
}

Remove-Item -Path (Join-Path $progsFolder 'ytm-rs.lnk') -ErrorAction SilentlyContinue
