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

Local reference notes and floor images may be present in `for_ai/notas_orientacion/`; that directory was untracked during this documentation review. They are design inputs, not packaged application assets or a delivered feature. This guide does not depend on them being available in a fresh clone.

## Verification

From `npi/`:

```bash
fvm flutter test test/orientation_test.dart test/orientation_page_test.dart
```

Existing tests cover location/viewmodel behaviour and page states using fake dependencies. They do not exercise native device GPS.

On an Android device or emulator, open orientation and request the distance. Check location enabled and permission granted, disabled location, denied permission and retry after enabling it. On an emulator, set a simulated position to check each proximity range and refresh the displayed distance.
