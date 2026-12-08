. $PSScriptRoot\..\ytm-rs.install\update.ps1

function global:au_SearchReplace {
    @{
        "$($Latest.PackageName).nuspec" = @{
            "(\<dependency .+?`"$($Latest.PackageName).install`" version=)`"([^`"]+)`"" = "`$1`"[$($Latest.Version)]`""
            "(?i)(<releaseNotes>)(.*)(</releaseNotes>)"                              = "`$1https://github.com/grapedjuice/ytm-rs/releases/tag/v$($Latest.Version)`$3"
        }
    }
}

# Left empty intentionally
function global:au_BeforeUpdate { }

Update-Package -ChecksumFor none
