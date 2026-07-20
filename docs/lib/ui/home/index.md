# Home UI (`lib/ui/home/`)

Contains the primary feed where users view their recently captured memories.

## Files

- `home_screen.dart`: The main timeline view. It watches the `memoriesProvider` to display a list of all memories, newest first.
- `memory_ribbon_item.dart`: The individual card or ribbon UI component for a memory in the list. It displays the raw text snippet and visual indicators for the AI-extracted emotion.
- `date_rail.dart`: A UI component that provides a visual timeline rail on the side of the feed to indicate when memories were captured.
