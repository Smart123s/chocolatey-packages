Import-Module chocolatey-au
. $([System.IO.Path]::Combine("..", '_scripts', 'Get-GitHubLatestReleaseLinks.ps1'))

function global:au_SearchReplace {
    @{
        "tools\chocolateyinstall.ps1" = @{
            "(?m)^(\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?m)^(\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        "ytm-rs.portable.nuspec" = @{
            "(?i)(<releaseNotes>)(.*)(</releaseNotes>)" = "`$1https://github.com/grapedjuice/ytm-rs/releases/tag/v$($Latest.Version)`$3"
        }
    }
}

function global:au_BeforeUpdate {
    $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64
}

function global:au_GetLatest {
    $download_page = Get-GitHubLatestReleaseLinks -User "grapedjuice" -Repository "ytm-rs"

    $url64 = $download_page.links | ? href -match 'ytm-rs-portable-[\d.]+\.zip$' | % href | select -First 1
    $version = ($url64 -split '/' | select -Last 1 -Skip 1).Replace('v', '')

    @{
        URL64   = 'https://github.com' + $url64
        Version = $version
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    try {
        Update-Package -ChecksumFor none
    } catch {
        $ignore = 'Unable to connect to the remote server'
        if ($_ -match $ignore) { Write-Host $ignore; 'ignore' } else { throw $_ }
    }
}
