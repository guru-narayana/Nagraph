# User Interface (`lib/ui/`)

The `ui/` directory contains all Flutter widgets, screens, and styling for the Nagraph application. The UI adheres to a strict dark mode aesthetic with frosted glass and amber accents.

## Key Files

- [`app_router.dart`](file:///home/guru/Projects/Nagraph/lib/ui/app_router.dart): Configures the routing for the entire application using the `go_router` package. Uses `ShellRoute` to wrap the main tabs (Home, Library, Account) with `AppShell`. Full-screen routes like the Capture modal and Memory Detail page use custom transitions (Slide and Fade, respectively).
- [`theme.dart`](file:///home/guru/Projects/Nagraph/lib/ui/theme.dart): Contains the `NagraphTheme` class which defines the global design tokens. It configures a pure black background, warm amber (`#FFB347`) accents, and uses `GoogleFonts.dmSansTextTheme`. It also provides a helper `emotionColor()` to map AI-extracted emotions to specific pastel colors.

## Subdirectories

- [`shell/`](file:///home/guru/Projects/Nagraph/docs/lib/ui/shell/index.md): The persistent scaffolding for bottom navigation.
- [`home/`](file:///home/guru/Projects/Nagraph/docs/lib/ui/home/index.md): The main feed of memories.
- [`capture/`](file:///home/guru/Projects/Nagraph/docs/lib/ui/capture/index.md): The modal for capturing new memories.
- [`memory_detail/`](file:///home/guru/Projects/Nagraph/docs/lib/ui/memory_detail/index.md): The detailed view of a single memory and its metadata.
- [`library/`](file:///home/guru/Projects/Nagraph/docs/lib/ui/library/index.md): The searchable library view of all memories.
- [`account/`](file:///home/guru/Projects/Nagraph/docs/lib/ui/account/index.md): User account and data management.
- [`settings/`](file:///home/guru/Projects/Nagraph/docs/lib/ui/settings/index.md): App settings (e.g., AI provider configuration).
- [`shared/`](file:///home/guru/Projects/Nagraph/docs/lib/ui/shared/index.md): Reusable UI components.
