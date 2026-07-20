# Capture UI (`lib/ui/capture/`)

Contains the interface for capturing new memories.

## Files

- `capture_modal.dart`: A full-screen modal (animated via `SlideTransition` in the router) where the user types their free-form memory text. Upon saving, it triggers the `AIProcessingService` in a fire-and-forget manner to process the text in the background while immediately returning the user to the app.
