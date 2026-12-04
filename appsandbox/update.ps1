$ErrorActionPreference = 'Stop'
Import-Module chocolatey-au
. (Join-Path $PSScriptRoot '..\_scripts\Get-GitHubLatestReleaseLinks.ps1')

function global:au_SearchReplace {
    @{
        '.\tools\VERIFICATION.txt' = @{
            '(?i)(Download:).*' = "`${1} $($Latest.URL64)"
            '(?i)(sha256:).*'   = "`${1} $($Latest.Checksum64)"
        }
    }
}

function global:au_BeforeUpdate {
    $Latest.FileType = 'zip'
    Get-RemoteFiles -Purge -NoSuffix -FileNameBase 'appsandbox'

    $zipPath = Join-Path (Resolve-Path '.\tools') 'appsandbox.zip'
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
    try {
        $applications = @($archive.Entries | Where-Object { $_.FullName -ieq 'AppSandbox.exe' })
        if ($applications.Count -ne 1) {
            throw 'The downloaded ZIP does not contain AppSandbox.exe at the archive root.'
        }
    } finally {
        $archive.Dispose()
    }
}

function global:au_GetLatest {
    $downloadPage = Get-GitHubLatestReleaseLinks -User 'jamesstringer90' -Repository 'appsandbox'
    $url = $downloadPage.links | Where-Object href -match '/AppSandbox-[\d.]+-win-x64\.zip$' |
        Select-Object -First 1 -ExpandProperty href

    if (!$url -or $url -notmatch '/download/v?(?<version>\d+\.\d+\.\d+)/') {
        throw 'Could not find a stable Windows x64 App Sandbox release.'
    }
    $version = $Matches['version']

    @{
        URL64   = ([Uri]::new([Uri]'https://github.com', $url)).AbsoluteUri
        Version = $version
    }
}

Push-Location $PSScriptRoot
try {
    update -ChecksumFor none
} catch {
    $ignore = 'Unable to connect to the remote server'
    if ($_ -match $ignore) { Write-Host $ignore; 'ignore' } else { throw $_ }
} finally {
    Pop-Location
}
