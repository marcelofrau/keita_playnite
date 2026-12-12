param(
    [string]$PlaynitePath,
    [string]$UserDataPath,
    [switch]$ConfirmUpdate
)

$ErrorActionPreference = 'Stop'
$ThemeId = 'KeitaClassicGreen_9ce3d6c6-bc66-4e31-bd8a-fc709f9d5a77'

function Get-PlayniteInstallations {
    $paths = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($process in @(Get-Process Playnite.DesktopApp, Playnite.FullscreenApp -ErrorAction SilentlyContinue)) {
        try {
            if ($process.Path) { [void]$paths.Add((Split-Path -Parent $process.Path)) }
        } catch {
            Write-Warning "Could not inspect a running Playnite process: $($_.Exception.Message)"
        }
    }
    $registryPaths = @(
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    foreach ($entry in @(Get-ItemProperty $registryPaths -ErrorAction SilentlyContinue)) {
        if ($entry.DisplayName -match '^Playnite(?:\s|$)' -and $entry.InstallLocation) {
            [void]$paths.Add($entry.InstallLocation.Trim('"'))
        }
    }
    foreach ($path in @(
        (Join-Path $env:LOCALAPPDATA 'Playnite'),
        (Join-Path $env:ProgramFiles 'Playnite'),
        'C:\Apps\Playnite'
    )) {
        [void]$paths.Add($path)
    }
    foreach ($path in $paths) {
        if (Test-Path -LiteralPath (Join-Path $path 'Playnite.DesktopApp.exe') -PathType Leaf) {
            $path
        }
    }
}

function Assert-SafeDirectory([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
        throw "Directory does not exist: $Path"
    }
    $directory = Get-Item -LiteralPath $Path -Force
    while ($directory) {
        if ($directory.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Symbolic links and junctions are not supported: $($directory.FullName)"
        }
        $directory = $directory.Parent
    }
}

function Get-PlayniteDataDirectory([string]$InstallDirectory, [string]$AppDataDirectory) {
    if (Test-Path -LiteralPath (Join-Path $InstallDirectory 'unins000.exe') -PathType Leaf) {
        return (Join-Path $AppDataDirectory 'Playnite')
    }
    return $InstallDirectory
}

function Install-KeitaTheme {
    param(
        [Parameter(Mandatory)][string]$DataDirectory,
        [Parameter(Mandatory)][string]$SourceDirectory,
        [switch]$AllowUpdate
    )

    Assert-SafeDirectory $DataDirectory
    Assert-SafeDirectory $SourceDirectory
    $links = @(Get-ChildItem -LiteralPath $SourceDirectory -Force -Recurse |
        Where-Object { $_.Attributes -band [IO.FileAttributes]::ReparsePoint })
    if ($links.Count -gt 0) {
        throw "Theme source contains a symbolic link or junction: $($links[0].FullName)"
    }
    $sourceManifest = Join-Path $SourceDirectory 'theme.yaml'
    if (-not (Test-Path -LiteralPath $sourceManifest -PathType Leaf) -or
        (Get-Content -LiteralPath $sourceManifest -Raw) -notmatch "(?m)^Id:\s*$([regex]::Escape($ThemeId))\s*$") {
        throw 'Theme source is missing or has an unexpected theme ID.'
    }
    $themes = Join-Path $DataDirectory 'Themes'
    $desktop = Join-Path $themes 'Desktop'
    foreach ($directory in @($themes, $desktop)) {
        if (Test-Path -LiteralPath $directory) {
            Assert-SafeDirectory $directory
        } else {
            New-Item -ItemType Directory -Path $directory -ErrorAction Stop | Out-Null
        }
    }
    $destination = Join-Path $desktop $ThemeId
    $backup = $null
    if (Test-Path -LiteralPath $destination) {
        Assert-SafeDirectory $destination
        $manifest = Join-Path $destination 'theme.yaml'
        if (-not (Test-Path -LiteralPath $manifest -PathType Leaf) -or
            (Get-Content -LiteralPath $manifest -Raw) -notmatch "(?m)^Id:\s*$([regex]::Escape($ThemeId))\s*$") {
            throw "Existing folder is not a recognized Keita theme: $destination"
        }
        if (-not $AllowUpdate) {
            throw "Theme already exists. Confirm an update before replacing it: $destination"
        }
        $backupRoot = Join-Path $themes 'KeitaClassicGreen-backups'
        if (Test-Path -LiteralPath $backupRoot) {
            Assert-SafeDirectory $backupRoot
        } else {
            New-Item -ItemType Directory -Path $backupRoot -ErrorAction Stop | Out-Null
        }
        $backup = Join-Path $backupRoot ("{0}-{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'), [guid]::NewGuid().ToString('N'))
    }

    $staging = Join-Path $themes (".keita-install-{0}" -f [guid]::NewGuid().ToString('N'))
    Copy-Item -LiteralPath $SourceDirectory -Destination $staging -Recurse -ErrorAction Stop
    if ($backup) {
        Move-Item -LiteralPath $destination -Destination $backup -ErrorAction Stop
    }
    try {
        Move-Item -LiteralPath $staging -Destination $destination -ErrorAction Stop
    } catch {
        if ($backup -and -not (Test-Path -LiteralPath $destination)) {
            Move-Item -LiteralPath $backup -Destination $destination -ErrorAction Stop
        }
        throw
    }
    [PSCustomObject]@{ Destination = $destination; Backup = $backup }
}

if ($MyInvocation.InvocationName -ne '.') {
    if (-not $PlaynitePath) {
        $candidates = @(Get-PlayniteInstallations | Sort-Object)
        if ($candidates.Count -eq 1) {
            $PlaynitePath = $candidates[0]
            Write-Host "Found Playnite: $PlaynitePath"
        } elseif ($candidates.Count -gt 1) {
            Write-Host 'Multiple Playnite installations were found:'
            for ($i = 0; $i -lt $candidates.Count; $i++) {
                Write-Host ("  {0}. {1}" -f ($i + 1), $candidates[$i])
            }
            $choice = Read-Host 'Choose a number, or enter another installation directory'
            $number = 0
            if ([int]::TryParse($choice, [ref]$number) -and $number -ge 1 -and $number -le $candidates.Count) {
                $PlaynitePath = $candidates[$number - 1]
            } else {
                $PlaynitePath = $choice.Trim('"')
            }
        } else {
            $PlaynitePath = (Read-Host 'Playnite was not found. Enter its installation directory').Trim('"')
        }
    }
    Assert-SafeDirectory $PlaynitePath
    if (-not (Test-Path -LiteralPath (Join-Path $PlaynitePath 'Playnite.DesktopApp.exe') -PathType Leaf)) {
        throw "Playnite.DesktopApp.exe was not found in: $PlaynitePath"
    }
    if (@(Get-Process Playnite.DesktopApp, Playnite.FullscreenApp -ErrorAction SilentlyContinue).Count -gt 0) {
        throw 'Close all Playnite windows and tray processes before installing.'
    }
    if (-not $UserDataPath) {
        $UserDataPath = Get-PlayniteDataDirectory -InstallDirectory $PlaynitePath -AppDataDirectory $env:APPDATA
    }
    $destination = Join-Path (Join-Path (Join-Path $UserDataPath 'Themes') 'Desktop') $ThemeId
    if ((Test-Path -LiteralPath $destination) -and -not $ConfirmUpdate) {
        $answer = Read-Host "An existing theme will be backed up before updating. Continue? [y/N]"
        if ($answer -notmatch '^(?i:y|yes)$') {
            throw 'Installation cancelled; no existing theme was replaced.'
        }
        $ConfirmUpdate = $true
    }
    $result = Install-KeitaTheme -DataDirectory $UserDataPath -SourceDirectory (Join-Path $PSScriptRoot 'theme') -AllowUpdate:$ConfirmUpdate
    Write-Host "Installed: $($result.Destination)"
    if ($result.Backup) { Write-Host "Previous theme backed up: $($result.Backup)" }
    Write-Host 'Start Playnite and select Keita Classic Green in Desktop appearance settings.'
}
