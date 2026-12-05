$ErrorActionPreference = 'Stop'
$releaseScript = Join-Path $PSScriptRoot '../release.ps1'

function git { throw 'Dry run called git' }
function gh { throw 'Dry run called gh' }
function Invoke-RestMethod { throw 'Dry run called CurseForge' }

$plan = & $releaseScript -Version '99.0.0' -Changelog 'README.md' -DryRun | ConvertFrom-Json
$arguments = @($plan.githubArguments)
$expected = @('release', 'create', 'v99.0.0', '--title', 'WeaponSwap 99.0.0', '--notes-file')
$named = @($arguments | Where-Object { $_ -notlike '*.zip' -and $_ -notlike '*README.md' })
if ($arguments.Count -ne 8 -or (Compare-Object $named $expected -SyncWindow 0)) {
  throw "Unexpected GitHub arguments: $($arguments -join ', ')"
}
if ($plan.curseForgeMetadata.releaseType -cne 'release') { throw 'Unexpected CurseForge type' }
'Release plan OK'
