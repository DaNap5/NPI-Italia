# Events and sharing

[Back to feature status](../FEATURES.md)

Use cases: CU-E1–CU-E4. Sharing decision and implementation traceability: TASK-37–TASK-41; earlier QR investigation: NPP1-15.

## Entry points and flow

Home opens `lib/ui/events/widgets/event_screen.dart`. `EventsViewModel` loads events through `EventsRepository`, reads the active session and applies category preferences. Selecting an event opens `EventDetailScreen`, which retrieves it by ID and shows loading, detail or error/not-found content.

Guests receive events sorted by date ascending. Signed-in users receive each preferred category in preference order, with ascending dates within each category, followed by non-preferred events sorted by date. This does not produce a single chronological ordering across all preferred categories.

## Bundled event data

The active source is [expanded_events.csv](../../assets/expanded_events.csv), declared through the assets directory in [pubspec.yaml](../../pubspec.yaml). `assets/events.csv` also exists but is not the source selected by `EventsRepository.assetPath`.

`Event.fromCsvRow` reads columns by position, skips the first row as a header and expects eight columns:

```csv
id,title,emoji,category,description,location,date,url
example-001,Example event,💻,technology,"Description, with comma",ETSIIT,2026-11-10T18:30:00,
```

To add a sample event, append a row to the active CSV with a distinct ID, all eight columns and a date accepted by `DateTime.parse`. Quote fields containing commas. A missing URL is represented by an empty final field, not by removing the column.

Supported category names are `technology`, `sports`, `music`, `culture`, `education`, `socialevents` and `other`. The current parser falls back to `technology` for unknown names. Prefer valid names rather than relying on that fallback. Dates without an offset are interpreted as local date-times; there is no separate timezone policy.

## Sharing decision (CU-E4)

The implementation combines native text sharing through `share_plus` and an on-screen QR through `qr_flutter`. The native sheet lets the user choose an installed receiving application. The QR can convey data in person without a network connection.

`EventDetailScreen` builds a text message with title, formatted date, description and optional URL. The QR payload uses these exact keys:

```json
{
  "id": "example-001",
  "title": "Example event",
  "description": "Example description",
  "location": "ETSIIT",
  "date": "2026-11-10T18:30:00.000",
  "url": ""
}
```

The date uses `toIso8601String()` and a missing URL becomes an empty string. Dependency versions are maintained in `pubspec.yaml` and its lockfile.

Generating a QR does not implement receiving it: there is currently no scanner/import flow in the app. A generic QR reader may show the JSON, but importing an event requires future work. Saving an event to calendar and directions to its location are also pending.

## Verification

From `npi/`, run `fvm flutter test test/event_detail_screen_test.dart` for existing detail rendering tests. These tests do not cover sharing. One existing not-found assertion expects a different message from the current widget; inspect the actual test result before claiming success.

On Android:

1. Open the event list as a guest and check ascending date order.
2. Register with preferred categories and check category priority after login.
3. Open events with and without URLs and inspect the detail screen.
4. Open sharing and verify the native text includes the URL only when present.
5. Read the generated QR with an external reader and compare the JSON keys and values with the event. This verifies the payload, not import into this app.
