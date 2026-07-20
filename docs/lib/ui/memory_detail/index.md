# Memory Detail UI (`lib/ui/memory_detail/`)

Contains the detailed view for a single memory entry.

## Files

- `memory_detail_page.dart`: A dedicated screen that watches `singleMemoryProvider(id)`. It displays the full raw text, any attached photos, and the detailed structured metadata (chips for people, places, activities, topics, and the AI-generated summary). If the background AI processing is still in flight, this page shows a loading indicator for the metadata section.
