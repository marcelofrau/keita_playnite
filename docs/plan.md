# Design and verification plan

## Goal

Create a Playnite Desktop theme inspired by the original olive-green Steam
interface, while keeping the grid as the primary library view. Preserve access
to the other Playnite views and existing extensions.

## Approach

The theme overrides palette, shared controls and selected views while retaining
Playnite's default layouts and grid behavior. It does not claim to reproduce
the original Steam layout exactly. Refine the grid, menus and details based on
visual feedback.

Playnite merges matching theme resource dictionaries with its default theme.
See the [theme introduction](https://api.playnite.link/docs/tutorials/themes/introduction.html)
and [theme loading implementation](https://github.com/josefnemec/playnite/blob/master/source/Playnite/Themes.cs).
The built-in Classic Green and installed ClassicSteam themes were inspected as
references. Several dictionaries are adapted from Playnite's default theme;
see `THIRD_PARTY_LICENSES.md`.

## Checklist

- [x] Create a separate theme and olive palette.
- [x] Preserve Playnite's grid and other built-in views.
- [x] Add an olive selection border, rounded cover mask and solid library background.
- [x] Load and review the theme interactively in Playnite.
- [ ] Check the log for theme load errors and complete a systematic review of
  grid, covers, selection, sidebar, menus, dialogs and game details.
- [ ] Test text contrast, different window sizes and missing covers.
- [ ] Disable background image animation in Playnite settings.
- [ ] Compare navigation responsiveness under equivalent conditions.
- [ ] Iterate on visual feedback and document any failed approaches.
- [ ] Audit unused extensions separately before disabling or removing them.

## Bottom grid details

- Place the details panel below the grid at a fixed height.
- Keep three columns: cover and actions; game metadata; description and notes.
- Preserve Playnite's named template parts, commands and visibility settings.
- Keep metadata and description independently scrollable.
- Test missing cover, no selection, long text and resizing
  in Playnite before treating the layout as complete.
- README screenshots must be real captures, never mockups presented as the app.
- The artwork column is narrow, with actions below a larger cover. The wider
  metadata column has two subcolumns; description occupies the narrower right
  column. The panel leaves less vertical space for the cover grid.
- The first revision gave artwork 225 px and panel 410 px. Capping the cover
  at 280 px did not prevent buttons from scrolling. This layout is superseded
  by the bottom-row arrangement below.
- Feedback on the 410 px panel: actions scrolled below tall covers, and
  metadata spread too far across wide windows. Use a 380 px panel; place
  actions in a bottom row and let the cover scale in the remaining row.
  Keep the artwork column fixed, cap metadata at 850 px, and tighten label
  spacing. Verify portraits, wide covers, narrow windows and long links in
  Playnite. The previous scroll-based artwork layout did not meet this goal.
- A follow-up screenshot showed the cover left-aligned, buttons wider than
  the art, and a long list of links wrapping inside the right subcolumn.
  Center the cover and 200 px action row together, move links below both
  metadata subcolumns, strengthen the title, and return 20 px to the grid
  by reducing the panel to 360 px. Keep individual links clickable.
  Verify image scaling and link wrapping at different window sizes; leading
  commas can still appear after wrapping in Playnite's current item template.
- The installation folder remains a clickable button. Truncate only its
  displayed path with a character ellipsis in its constrained metadata cell;
  show the full path in the tooltip and preserve the original command and
  accessibility name. Verify short and long paths in Playnite.
- The game title and bordered close button share a header above all three
  columns. Verify title truncation and close behavior in Playnite.
- Play and More use icon templates while preserving their original content for
  tooltips and accessibility; context actions retain their text labels.
- Metadata lists wrap horizontally and use comma separators without replacing
  Playnite's item commands. Verify empty, single and multiple items in Playnite.
- A headless WPF check covers separator visibility for zero, one and three
  items. A first attempt using `xml:space="preserve"` also preserved template
  indentation; the final style uses a comma and right margin instead.
- The sidebar and standard window title bars share a lighter olive surface.
  Verify title dragging, window buttons and sidebar positions in Playnite.
- Details view uses the grid's dark green content background. Verify both
  list positions and games with and without background images.
- Popup backgrounds use a 93% opaque olive brush. The notification panel
  retains an opaque surface. Check menus, nested menus, dropdowns and calendar
  against light and dark content in Playnite.
- Menus and dropdowns use a shared drop shadow with surrounding space to reduce
  clipping. Verify screen-edge placement, legibility, interaction and
  performance in Playnite; the calendar popup is unchanged.
- Menu and dropdown surfaces use a 3 px corner radius. Verify long lists,
  submenu corners and selection highlights against the rounded edges.
- The shared control radius is 3 px for inputs, selectors and other controls
  that use Playnite's `ControlCornerRadius` resource. Window frames remain
  unchanged. Check focus outlines and child content at rounded corners.

## Constraints

- Do not overwrite built-in or installed themes.
- Do not modify the user's library, extensions, or configuration automatically.
- No claim of performance improvement without before-and-after measurement.
- Broad compatibility and appearance remain incompletely verified across views.
- The cover mask scales with grid zoom; its radius is approximately 3 pixels
  at a 172 × 229 cover size. Opacity masks may affect rendering performance.

## Packaging and releases

- Publish a versioned ZIP containing the theme, installer, README and Playnite
  license notice. Playnite's official `.pthm` packaging requires Toolbox;
  this project does not fabricate that format.
- Detect Playnite's running process, common install paths and uninstall
  registry entries. Ask the user when multiple candidates exist or none is
  found. Allow an explicit user-data directory for custom profiles.
- Default the data directory to the program directory for portable installs
  and `%APPDATA%\Playnite` for standard installs, matching Playnite 10.67.
- Never overwrite an unknown existing directory. Require confirmation before
  updating this theme, move the old copy to a backup, and restore it if the
  new installation fails. Never alter Playnite's settings or game library.
- CI validates XAML, metadata separators and installation scenarios on Windows.
  Version tags must match `theme/theme.yaml` before creating a release.
- Verify installation in temporary fixtures, the published ZIP and the
  GitHub Actions run. Visual Playnite testing remains separate.
- The README uses the screenshots in `docs/snapshots/` and the project banner
  in `docs/social-preview.png`. The matching SVG is the editable artwork.
- Release v1.10.13 is the first stable ZIP after v0.10.9 preview. Its tag must
  match the manifest, and CI publishes the curated notes in
  `docs/releases/v1.10.13.md` rather than auto-generated commit notes.

## Visual feedback

- Version 0.2.0: the user still saw dark blue grid borders and did not see
  rounded corners. Version 0.3.0 explicitly colors the item background and
  cover padding, and draws selection above the cover. Visual validation pending.
- Version 0.3.0 gives the grid and its details panel a darker green surface;
  surrounding areas keep the lighter olive background.
- Version 0.4.0 replaces inherited blue brushes and fixed search/top-panel
  colors, styles text selection, progress bars and scrollbar thumbs, and uses
  Oxanium for common text. Runtime and visual verification are pending.
- Version 0.5.0 styles shared group boxes, links and data grids for statistics
  and extension windows. Extensions can define their own visuals, which may not
  use these shared styles. Verify each window in Playnite.
- Version 0.6.0 darkens text inputs, password inputs, combo boxes and slider
  tracks. Progress bars already have a dark track. Check contrast and disabled
  states in real windows.
- Version 0.7.0 gives standard and Play buttons lighter olive surfaces, rounded
  corners and subtle inset highlights. Icon-only buttons retain their existing
  styles. Verify hover, focus, pressed and disabled states in real windows.
- Version 0.8.0 strengthens button bevel contrast and darkens Playnite's custom
  list and filter selectors as well as standard combo boxes.
- Version 0.9.0 adds bordered title-bar controls and a muted red close button
  for Playnite's standard and main window styles. Verify both window types.
- Version 0.9.2 darkens shared ListView surfaces and uses a lighter olive
  column header, including the game editor's ROM list. Other ListViews inherit
  this change; verify selection, column resizing and contrast.
