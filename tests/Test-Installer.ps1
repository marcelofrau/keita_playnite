$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'Install-Theme.ps1')

$fixture = Join-Path ([IO.Path]::GetTempPath()) ("keita-test-{0}" -f [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $fixture | Out-Null
try {
    $data = Join-Path $fixture 'data'
    New-Item -ItemType Directory -Path $data | Out-Null
    $appData = Join-Path $fixture 'appdata'
    New-Item -ItemType Directory -Path $appData | Out-Null
    if ((Get-PlayniteDataDirectory -InstallDirectory $data -AppDataDirectory $appData) -ne $data) {
        throw 'Portable data directory detection failed.'
    }
    New-Item -ItemType File -Path (Join-Path $data 'unins000.exe') | Out-Null
    if ((Get-PlayniteDataDirectory -InstallDirectory $data -AppDataDirectory $appData) -ne (Join-Path $appData 'Playnite')) {
        throw 'Standard data directory detection failed.'
    }
    $config = Join-Path $data 'config.json'
    Set-Content -LiteralPath $config -Value '{"keep":true}'
    $source = Join-Path $root 'theme'

    $first = Install-KeitaTheme -DataDirectory $data -SourceDirectory $source
    if (-not (Test-Path -LiteralPath (Join-Path $first.Destination 'theme.yaml')) -or $first.Backup) {
        throw 'Fresh installation failed.'
    }
    Set-Content -LiteralPath (Join-Path $first.Destination 'user-file.txt') -Value 'preserve'
    $refused = $false
    try {
        Install-KeitaTheme -DataDirectory $data -SourceDirectory $source | Out-Null
    } catch {
        $refused = $true
    }
    if (-not $refused -or -not (Test-Path -LiteralPath (Join-Path $first.Destination 'user-file.txt'))) {
        throw 'Unconfirmed update was not safely refused.'
    }
    $updated = Install-KeitaTheme -DataDirectory $data -SourceDirectory $source -AllowUpdate
    if (-not (Test-Path -LiteralPath (Join-Path $updated.Backup 'user-file.txt')) -or
        -not (Test-Path -LiteralPath (Join-Path $updated.Destination 'theme.yaml'))) {
        throw 'Update did not preserve the previous installation.'
    }
    if ((Get-Content -LiteralPath $config -Raw).Trim() -ne '{"keep":true}') {
        throw 'Playnite configuration was changed.'
    }

    $unknownData = Join-Path $fixture 'unknown'
    $unknownTheme = Join-Path (Join-Path (Join-Path $unknownData 'Themes') 'Desktop') $ThemeId
    New-Item -ItemType Directory -Path $unknownTheme -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $unknownTheme 'theme.yaml') -Value 'Id: unrelated'
    $refused = $false
    try {
        Install-KeitaTheme -DataDirectory $unknownData -SourceDirectory $source -AllowUpdate | Out-Null
    } catch {
        $refused = $true
    }
    if (-not $refused -or (Get-Content (Join-Path $unknownTheme 'theme.yaml') -Raw) -notmatch 'unrelated') {
        throw 'Unknown theme folder was not protected.'
    }
    if (@(Get-Process Playnite.DesktopApp, Playnite.FullscreenApp -ErrorAction SilentlyContinue).Count -eq 0) {
        $fakeInstall = Join-Path $fixture 'fake-playnite'
        $customData = Join-Path $fixture 'custom-data'
        New-Item -ItemType Directory -Path $fakeInstall, $customData | Out-Null
        New-Item -ItemType File -Path (Join-Path $fakeInstall 'Playnite.DesktopApp.exe') | Out-Null
        & powershell.exe -NoProfile -File (Join-Path $root 'Install-Theme.ps1') -PlaynitePath $fakeInstall -UserDataPath $customData
        if ($LASTEXITCODE -ne 0 -or
            -not (Test-Path -LiteralPath (Join-Path (Join-Path (Join-Path (Join-Path $customData 'Themes') 'Desktop') $ThemeId) 'theme.yaml'))) {
            throw 'Installer entry point failed with explicit paths.'
        }
    } else {
        Write-Output 'Entry-point test skipped because Playnite is running.'
    }
    Write-Output 'Installer checks passed: portable and standard paths, fresh install, confirmation, backup and unknown-folder protection.'
} finally {
    if (Test-Path -LiteralPath $fixture) {
        Remove-Item -LiteralPath $fixture -Recurse -Force
    }
}
