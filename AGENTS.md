# Project Guide

## Project

Keita Classic Green is a Playnite Desktop theme inspired by the original
olive-green Steam interface. The primary view is the game-cover grid.
Theme source lives in `theme/`; see `docs/plan.md` for design and test history.

## Development

- Preserve Playnite's named template parts, bindings, commands and accessibility.
- Maintain the existing olive palette and avoid unnecessary animations.
- Changes to shared controls can affect game editing, statistics and extensions.
  Check all affected views, including hover, selection, focus and disabled states.
- The theme uses Oxanium when installed; do not replace icon fonts.
- Compare performance changes on the same library and machine. Do not claim a
  speed improvement without before-and-after measurements.
- Validate changed XAML as XML, then test in Playnite. XML validation alone
  does not prove that WPF can load a theme or that it looks correct.
- Document visual changes and failed approaches in `docs/plan.md`.

## Installation and safety

See `README.md` for manual installation. Never overwrite Playnite's built-in
themes, the user's library, extensions or configuration. Check the installed
theme for local changes before updating it. Restart Playnite to load changes.

Some theme dictionaries derive from Playnite's default theme. Preserve the
copyright notice and license in `THIRD_PARTY_LICENSES.md`.
