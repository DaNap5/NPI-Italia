# Architecture and application flow

[Back to README](../../README.md)

## Organisation

The project follows the team's [MVVM design direction](https://npi-ugr-international.atlassian.net/wiki/spaces/NPI/pages/8912897/):

- `lib/ui/`: feature screens and widgets, with viewmodels handling presentation state and interactions.
- `lib/data/repositories/`: access to application data, including users, sessions, events, friends and calendar commitments.
- `lib/data/services/`: platform-facing operations; `LocationService` wraps geolocation.
- `lib/domain/models/`: shared data types. Dedicated domain use cases are intended for complex reusable logic when needed; the current code does not have a separate use-case implementation layer.

A typical flow is view → viewmodel → repository → storage or service, followed by a state update in the view. Several viewmodels use `ChangeNotifier`; calendar instead exposes an asynchronous query and its screen manages loading state with `setState`.

This is an architectural direction, not a description of uniform enforcement: event details access their repository directly and implement sharing in the widget; user repositories access `SharedPreferences` directly.

## Startup and navigation

`lib/main.dart` initialises Flutter bindings, restores the username through `UserRepository.getUserSession()` and launches `HomePage`. Home changes its greeting and account actions depending on whether a username is present. Navigation uses `Navigator` and `MaterialPageRoute`.

```mermaid
flowchart TD
    Start[main.dart: restore local session] --> Home[HomePage]
    Home --> Calendar[Horarios: CalendarScreen]
    Home --> Events[EventsMainPage]
    Events --> Detail[EventDetailScreen]
    Home --> Orientation[OrientationPage]
    Home -->|Guest| Login[LoginPage]
    Home -->|Guest| Register[RegisterPage]
    Login -->|Successful login| Home
    Register -->|Successful registration| Home
    Home -->|Signed in| Profile[UserPage]
    Home -->|Signed in| Social[FriendsGroupPage]
    Social --> Friends[Friends tab]
    Social --> Groups[Groups tab: placeholder]
    Profile -->|Logout| Home
```

Home also provides logout for signed-in users. The module buttons are visible to guests and signed-in users. In particular, calendar access is currently not restricted to authenticated users.

The `Horarios` button opens `lib/ui/calendar/widgets/calendar_screen.dart`. The separate `lib/ui/timetables/widgets/timetables_screen.dart` is a placeholder and is not this button's destination.

## Data and persistence

| Data | Current source | Behaviour |
|---|---|---|
| Accounts | `SharedPreferences`, key `usuarios` | JSON user records with bcrypt password hashes; local to this installation |
| Active session | `SharedPreferences`, key `user_session` | Stores the active username and restores it at startup |
| Friend relationships | `SharedPreferences`, key `friend_relationships` | Directed owner/friend records between locally registered accounts |
| Events | `assets/expanded_events.csv` | Bundled sample data parsed by `EventsRepository` |
| Calendar commitments | `CalendarRepository` | In-memory examples for two courses, dated relative to repository creation |
| Location | Device via `LocationService` | Position and straight-line distance to a fixed ETSIIT reference point |
| Orientation zones | `lib/ui/orientation/data/*_zones.dart` | Bundled static map geometry and provisional descriptions; no remote or editable storage |
| Groups | Empty `GroupsRepository` | No implemented group storage |

There is no remote account backend or cross-device friendship synchronisation. Academic information is stored as text; a structured user `courseId` is not currently connected to calendar selection.

## Feature details

See [feature status](FEATURES.md), [events](features/events.md), [calendar](features/calendar.md) and [orientation](features/orientation.md) for rules, source paths, limitations and checks. The [domain README](../lib/domain/README.md) explains where shared models and future complex logic belong.
