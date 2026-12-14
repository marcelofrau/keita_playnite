![Keita Classic Green — a Playnite Desktop theme](docs/social-preview.png)

# Keita Classic Green

**A little old Steam. A lot of Playnite.**

Keita Classic Green brings the olive tones and understated controls of the
classic Steam era to Playnite Desktop, with a cover grid at the heart of your
library.

> Tested with Playnite 10.67. Other versions and third-party extension screens
> have not been fully verified.

## Features

- **Classic palette** — olive surfaces, dark green panels and warm text.
- **Cover-first library** — a grid with subtle rounded corners.
- **Game details below the grid** — a fixed-height panel with three
  columns for artwork and actions, metadata, and description.
- **Desktop controls** — themed inputs, lists, buttons and title-bar controls.
- **Oxanium typography** — used when the font is installed on your system.

The theme does not bundle fonts, extensions or images. Some Playnite controls
retain their own animations.

## Preview

### Grid view

![Cover grid with the bottom game details panel](docs/snapshots/grid-view.png)

### Details view

![Game details and artwork](docs/snapshots/detail-view.png)

### List view

![Game library in list view](docs/snapshots/list-view.png)

### Settings

![Playnite settings with the theme applied](docs/snapshots/settings.png)

## Install

### Release ZIP

1. Download the latest ZIP from [Releases](https://github.com/marcelofrau/keita_playnite/releases)
   and extract it. Current stable release:
   [v1.10.13](https://github.com/marcelofrau/keita_playnite/releases/tag/v1.10.13).
2. Close Playnite completely, including its tray process.
3. In the extracted folder, run the installer in PowerShell:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-Theme.ps1
   ```

   The installer looks for Playnite and asks for its installation folder if it
   cannot find it. When multiple installations are found, choose one.
4. Start Playnite, select **Keita Classic Green** in Desktop appearance
   settings, and switch to Grid view.

The installer detects portable versus standard installs. To specify a location
or a custom Playnite user-data directory, use:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-Theme.ps1 -PlaynitePath "C:\Apps\Playnite" -UserDataPath "D:\PlayniteData"
```

Omit `-UserDataPath` when using Playnite's default data location. Existing
copies of this theme require confirmation before updating; the installer saves
the previous folder under `Themes/KeitaClassicGreen-backups`. It refuses to
replace a folder whose manifest has a different theme ID. It does not change
your library or Playnite settings. Symbolic links and junctions in installation
paths are not supported.

### Manual installation

1. Download this repository or the release ZIP and extract it.
2. Copy the `theme` folder into your Playnite Desktop themes directory:

   ```text
   <Playnite data directory>/Themes/Desktop/
   ```

3. Rename the copied folder to:

   ```text
   KeitaClassicGreen_9ce3d6c6-bc66-4e31-bd8a-fc709f9d5a77
   ```

4. Restart Playnite, select **Keita Classic Green** in Desktop appearance
   settings, and switch to Grid view.
For a quieter background, disable background image animation in Playnite's
appearance settings. This setting is not controlled by the theme.

Keep your existing themes as a fallback. To update, close Playnite and replace
only the installed copy of this theme. The source of truth is `theme/`.

## Project map

```text
theme/                   Playnite theme manifest and XAML resources
Install-Theme.ps1        Windows installer
scripts/                 Release packaging
docs/plan.md             Design, feedback and verification history
tests/                   Theme, installer and package checks
.github/workflows/       Windows CI and tag-triggered releases
AGENTS.md                Project-specific development guidance
THIRD_PARTY_LICENSES.md  Notices for adapted Playnite files
```

## Compatibility and development

The theme has been used interactively with Playnite 10.67. Other versions,
window sizes and extension-provided interfaces still need testing. The bottom
details layout is a new change and requires a fresh Playnite test.

Theme dictionaries override parts of Playnite's default Desktop theme. Read
the [project plan](docs/plan.md) and
[Playnite theme documentation](https://api.playnite.link/docs/tutorials/themes/introduction.html)
before making changes. Adapted Playnite files retain their
[third-party license notice](THIRD_PARTY_LICENSES.md).
