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

## Constraints

- Do not overwrite built-in or installed themes.
- Do not modify the user's library, extensions, or configuration automatically.
- No claim of performance improvement without before-and-after measurement.
- Broad compatibility and appearance remain incompletely verified across views.
- The cover mask scales with grid zoom; its radius is approximately 3 pixels
  at a 172 × 229 cover size. Opacity masks may affect rendering performance.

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
