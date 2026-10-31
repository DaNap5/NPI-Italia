# Orientation and location

[Back to feature status](../FEATURES.md)

Related use cases: CU-O1–CU-O5. Current implementation delivers distance/proximity information, not the proposed navigation maps and routes.

## Entry points and flow

Home opens `lib/ui/orientation/orientation_page.dart`. The user presses `Actualizar distancia`; the page does not automatically request position on entry.

The flow is `OrientationPage` → `OrientationViewModel` → `LocationRepository` → `LocationService` → `geolocator`.

The repository checks whether device location is enabled, checks/requests permission and obtains a position. Disabled location, denied permissions and position acquisition failures return an unavailable result. Other uncaught failures produce the viewmodel's error state. The page shows initial, loading, success, unavailable or error content, with refresh/retry actions where appropriate.

## Distance and proximity

Distance is measured in metres to the fixed ETSIIT point `(37.197067, -3.624149)`. It is a straight-line distance, not a route length or reliable detection of being indoors.

| Distance | Classification |
|---|---|
| At most 180 m | `inside` |
| More than 180 m and at most 1500 m | `near` |
| More than 1500 m | `far` |

The current page displays the rounded distance, classification and thresholds. The viewmodel also exposes manual display modes, but the page does not wire them to map selection or manual controls. `widgets/inside_view.dart`, `near_view.dart` and `far_view.dart` are empty placeholders.

Android fine/coarse location permissions are declared in `android/app/src/main/AndroidManifest.xml`. Runtime permission handling is implemented through the location service and repository.

## Proposals and implementation gaps

[Confluence use cases](https://npi-ugr-international.atlassian.net/wiki/spaces/NPI/pages/6586369/) discuss 100 m / 2 km thresholds and maps/routes for different distances. The implemented thresholds are 180 m / 1500 m; changing them requires an explicit product decision.

Indoor floor maps, selectable zones, building information and step-by-step routing are not implemented. Location-dependent home screens and gesture interactions are also proposals, described in [Gestures / interactions](https://npi-ugr-international.atlassian.net/wiki/spaces/NPI/pages/11272193/).

## Proposed map and indoor navigation flow

The following design preserves the original orientation planning notes. It is a proposal for future implementation, not current application behaviour. The referenced floor images have been removed; suitable assets would need to be supplied before implementing the visual design.

### Choosing a view

| Location availability / proximity | Proposed view |
|---|---|
| GPS unavailable | Ask the user to choose the overhead floor map or the nearby-building view |
| GPS available, inside the ETSIIT area | Show the overhead floor map |
| GPS available, nearby | Show ETSIIT and neighbouring buildings; selecting a building draws a mock route arrow towards it |
| GPS available, far away | Show mock directions towards La Chana |

Both the nearby-building and far-away views should offer a “View ETSIIT map” button that opens the overhead floor map regardless of the user's location. The original notes do not define numerical distance thresholds for these views.

### Overhead floor map and points of interest

Show static floor images as layers, with a slider to select floors. Colour-coded zones identify building sections or points of interest. Each zone has a button that opens an information panel containing text and/or an image, plus a “How to get there” action.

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

These notes specify the intended presentation and interaction. Route calculation, map assets and the representation of building connections remain to be implemented.

## Verification

From `npi/`:

```bash
fvm flutter test test/orientation_test.dart test/orientation_page_test.dart
```

Existing tests cover location/viewmodel behaviour and page states using fake dependencies. They do not exercise native device GPS.

On an Android device or emulator, open orientation and request the distance. Check location enabled and permission granted, disabled location, denied permission and retry after enabling it. On an emulator, set a simulated position to check each proximity range and refresh the displayed distance.
