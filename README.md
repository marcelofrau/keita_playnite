# Keita Classic Green

A Playnite Desktop theme inspired by the olive-green Steam client. It uses a
subdued palette, a solid background and subtly rounded grid covers while
retaining Playnite's built-in controls and game details.

## Status

Tested interactively with Playnite 10.67; further visual and compatibility
testing is ongoing. The theme uses the Oxanium font when installed, but does
not bundle it. It does not bundle extensions or images. Inherited Playnite
controls may still animate.

## Manual installation

1. Copy the `theme` folder to Playnite's `Themes/Desktop` directory, renaming
   the copy to `KeitaClassicGreen_9ce3d6c6-bc66-4e31-bd8a-fc709f9d5a77`.
2. Restart Playnite, select **Keita Classic Green** in Desktop appearance
   settings, and select Grid view.
3. Disable background image animation in Playnite's appearance settings.
   This is a Playnite setting, not a setting controlled by this theme.

Keep the existing themes as a fallback. To update the prototype, replace only
the copied theme folder after closing Playnite. The source of truth is `theme/`
in this repository.

## Design and verification

See [the project plan](docs/plan.md). Some XAML files are adapted from
Playnite's default theme; see [third-party licenses](THIRD_PARTY_LICENSES.md).
Theme resource overrides follow
[Playnite's theme documentation](https://api.playnite.link/docs/tutorials/themes/introduction.html).
