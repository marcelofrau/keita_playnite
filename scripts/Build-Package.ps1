param([string]$OutputDirectory = (Join-Path $PSScriptRoot '..\dist'))

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$manifest = Get-Content (Join-Path $root 'theme\theme.yaml') -Raw
if ($manifest -notmatch '(?m)^Version:\s*(\d+\.\d+\.\d+)\s*$') {
    throw 'Theme manifest must contain a three-part version.'
}
$version = $Matches[1]
if (-not (Test-Path -LiteralPath $OutputDirectory)) {
    New-Item -ItemType Directory -Path $OutputDirectory | Out-Null
}
$archive = Join-Path (Resolve-Path -LiteralPath $OutputDirectory).Path "KeitaClassicGreen-v$version.zip"
if (Test-Path -LiteralPath $archive) {
    throw "Package already exists; refusing to overwrite: $archive"
}
Compress-Archive -LiteralPath @(
    (Join-Path $root 'theme'),
    (Join-Path $root 'docs'),
    (Join-Path $root 'Install-Theme.ps1'),
    (Join-Path $root 'README.md'),
    (Join-Path $root 'THIRD_PARTY_LICENSES.md')
) -DestinationPath $archive
Write-Output $archive
