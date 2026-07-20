# App Shell UI (`lib/ui/shell/`)

Defines the persistent scaffolding for the application's navigation.

## Files

- `app_shell.dart`: Implements the `AppShell` widget which wraps the main tabs (Memories, Library, Account). It provides a custom bottom navigation bar (`_NagraphBottomBar`) with a frosted-glass look on a pure-black background. It features an `AnimatedFAB` centered and docked in the bottom bar as the primary capture call-to-action, floating over the bottom bar content. The bottom bar utilizes custom `_NavItem` widgets for the tab icons (using `Icons.grain_rounded`, `Icons.photo_library_outlined`, and `Icons.person_outline_rounded`).
