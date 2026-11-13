# Orientation and location

[Back to feature status](../FEATURES.md)

Related use cases: CU-O1–CU-O5. The current UI provides manual map selection and provisional zone information. Indoor routing is not implemented.

## Entry points and flow

Home opens `lib/ui/orientation/orientation_page.dart`, where the user chooses the overhead floor map (`InsideView`) or the provisional exterior image (`NearView`). The exterior view also links to the floor map. This flow does not request GPS or automatically select a view from proximity.

## Floor maps and zone information

`InsideView` displays seven bundled floor images, from Sótano through Quinta, with colour-coded polygons, numbered markers, a legend, zoom/pan and a floor slider. Compact mobile landscape controls use a vertical slider and reset icon. Changing floors preserves the map transform; reset restores it.

Every numbered marker opens a right-hand modal with the zone name, current floor and provisional Spanish description. Its width is capped at 360 logical pixels and 85% of available width. It respects safe areas, keeps the header/close button fixed and scrolls the content. The background is dimmed and blocked; close, background tap and Back dismiss the panel while preserving floor, zoom and pan.

### Content storage and responsibilities

- `lib/ui/orientation/models/map_zone.dart` defines the immutable, presentation-specific `MapZone`, including its required `description`.
- The seven `lib/ui/orientation/data/*_zones.dart` catalogues store descriptions alongside the existing zone IDs, names, colours and geometry. These constants are bundled with the application; editing copy requires a new build. There is no database, network request or user-editable persistence for this content.
- `FloorMap` reports the selected zone through `onZoneTap`. `InsideView` retains its existing local map/modal state and passes the zone and the current floor name to `ZoneInfoPanel`, which only renders them. The floor label comes from `orientationFloors`, rather than being duplicated in each description.

This preserves the feature's existing static map catalogue structure. If content later needs remote loading or persistence, data access should move behind a repository following the project's MVVM direction.

All 14 zones have provisional descriptions for functionality testing. The comedor text includes the user-supplied TUI access requirement; library copy mentions computers, and first-floor classrooms are described as smaller than ground-floor classrooms. No opening hours, room availability or live service information is provided.

## Distance and proximity

Distance is measured in metres to the fixed ETSIIT point `(37.197067, -3.624149)`. It is a straight-line distance, not a route length or reliable detection of being indoors.

| Distance | Classification |
|---|---|
| At most 180 m | `inside` |
| More than 180 m and at most 1500 m | `near` |
| More than 1500 m | `far` |

The location repository and viewmodel retain distance/proximity support, but the current manual entry page does not display or invoke it. `widgets/far_view.dart` remains a placeholder.

Android fine/coarse location permissions are declared in `android/app/src/main/AndroidManifest.xml`. Runtime permission handling is implemented through the location service and repository.

## Proposals and implementation gaps

[Confluence use cases](https://npi-ugr-international.atlassian.net/wiki/spaces/NPI/pages/6586369/) discuss 100 m / 2 km thresholds and maps/routes for different distances. The implemented thresholds are 180 m / 1500 m; changing them requires an explicit product decision.

Floor maps and selectable zone descriptions are implemented as described above; step-by-step routing and automatic location-based view selection remain pending. Location-dependent home screens and gesture interactions are also proposals, described in [Gestures / interactions](https://npi-ugr-international.atlassian.net/wiki/spaces/NPI/pages/11272193/).

## Proposed map and indoor navigation flow

The following design preserves the original orientation planning notes. Only the floor-map and text-information subset described above is implemented. Other interactions below remain proposals; the current floor images are bundled in `assets/orientation/`.

### Choosing a view

| Location availability / proximity | Proposed view |
|---|---|
| GPS unavailable | Ask the user to choose the overhead floor map or the nearby-building view |
| GPS available, inside the ETSIIT area | Show the overhead floor map |
| GPS available, nearby | Show ETSIIT and neighbouring buildings; selecting a building draws a mock route arrow towards it |
| GPS available, far away | Show mock directions towards La Chana |

Both the nearby-building and far-away views should offer a “View ETSIIT map” button that opens the overhead floor map regardless of the user's location. The original notes do not define numerical distance thresholds for these views.

### Overhead floor map and points of interest

Show static floor images as layers, with a slider to select floors. Colour-coded zones identify building sections or points of interest. Selecting a zone opens an information panel about that place. The confirmed “Explorar facultad” design does not include a directions action from this panel; see [UX prototype](../UX_PROTOTYPE.md).

### Indoor directions

When the user requests directions to a zone:

1. Ask them to select their starting position on the map. GPS-based suggestions may be offered as mocked options; this does not assume GPS can determine the user's exact indoor position or floor.
2. Show a route with a text list of steps and the corresponding floor layers.
3. Keep the current step's floor opaque and make the other floors transparent. Keep the route arrow fixed across the 3D view and highlight the current instruction in bold.
4. Provide a “Next step” button to advance the highlighted instruction and, when needed, change which floor is opaque. The route arrow and overall map remain stable between steps.

For example, a route from floor 4 of building A to floor 3 of building B, connected by corridor A–B, could show:

1. Take the lift from floor 4 of building A down to floor 0 of building A.
2. Follow corridor A–B.
3. Arrive at floor 0 of building B.
4. Go up to floor 3 of building B.

These notes specify the intended presentation and interaction. Route calculation and the representation of building connections remain to be implemented.

## Verification

From `npi/`:

```bash
fvm flutter test test/orientation_test.dart test/orientation_page_test.dart test/orientation_zones_test.dart test/orientation_info_test.dart test/orientation_compact_test.dart
```

Tests cover location/viewmodel logic with fake dependencies, manual navigation, zone geometry, all 14 marker-to-description/floor associations, modal dismissal, preserved map state, rotation, safe areas and compact controls. Optional screenshot tests require their preview flags. These tests do not establish Android device compatibility.

For a manual Android check, open every floor and marker, verify the name/floor/text correspondence, scroll the panel and close it using X, background tap and Back. Check portrait and landscape, including rotation with an open panel, and verify that floor, zoom and pan are preserved after dismissal. GPS behaviour is not connected to this entry flow.
