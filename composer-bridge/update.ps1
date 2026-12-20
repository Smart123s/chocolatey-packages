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
    $Latest.FileType = 'exe'
    Get-RemoteFiles -Purge -NoSuffix -FileNameBase 'composer-bridge'
}

function global:au_GetLatest {
    $downloadPage = Get-GitHubLatestReleaseLinks -User 'better-lyrics' -Repository 'composer-bridge'
    $url = $downloadPage.links | Where-Object href -match '/composer-bridge-[\d.]+-windows-amd64\.exe$' |
        Select-Object -First 1 -ExpandProperty href

    if (!$url -or $url -notmatch '/download/v?(?<version>\d+\.\d+\.\d+)/') {
        throw 'Could not find a stable Windows x64 Composer Bridge release.'
    }
    $version = $Matches['version'] -replace '(?<=\.|\b)0+(?=\d)', ''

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
