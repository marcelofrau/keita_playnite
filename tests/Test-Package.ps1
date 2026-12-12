param([Parameter(Mandatory)][string]$Archive)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archivePath = (Resolve-Path -LiteralPath $Archive).Path
$zip = [IO.Compression.ZipFile]::OpenRead($archivePath)
try {
    $entries = @($zip.Entries | ForEach-Object { $_.FullName.Replace('\', '/') })
    foreach ($required in @(
        'theme/theme.yaml', 'theme/THIRD_PARTY_LICENSES.md', 'Install-Theme.ps1',
        'README.md', 'THIRD_PARTY_LICENSES.md', 'docs/social-preview.png',
        'docs/snapshots/grid-view.png', 'docs/snapshots/detail-view.png',
        'docs/snapshots/list-view.png', 'docs/snapshots/settings.png'
    )) {
        if ($required -notin $entries) {
            throw "Package is missing: $required"
        }
    }
    if (@($entries | Where-Object { $_ -match '(^|/)\.git(/|$)|(^|/)dist(/|$)' }).Count -gt 0) {
        throw 'Package contains repository or build metadata.'
    }
} finally {
    $zip.Dispose()
}

$fixture = Join-Path ([IO.Path]::GetTempPath()) ("keita-package-test-{0}" -f [guid]::NewGuid().ToString('N'))
try {
    [IO.Compression.ZipFile]::ExtractToDirectory($archivePath, $fixture)
    . (Join-Path $fixture 'Install-Theme.ps1')
    $data = Join-Path $fixture 'playnite-data'
    New-Item -ItemType Directory -Path $data | Out-Null
    $result = Install-KeitaTheme -DataDirectory $data -SourceDirectory (Join-Path $fixture 'theme')
    if (-not (Test-Path -LiteralPath (Join-Path $result.Destination 'theme.yaml'))) {
        throw 'Installation from the extracted ZIP failed.'
    }
    Write-Output 'Package contents and installation from the extracted ZIP validated.'
} finally {
    if (Test-Path -LiteralPath $fixture) {
        Remove-Item -LiteralPath $fixture -Recurse -Force
    }
}
