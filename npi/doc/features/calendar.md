# Calendar: next commitment

[Back to feature status](../FEATURES.md)

Use case: CU-C1. Related tasks: TASK-53–TASK-57.

## Entry points and data

Home's `Horarios` button opens `lib/ui/calendar/widgets/calendar_screen.dart`. `CalendarScreen` queries `CalendarViewModel`, which uses `CalendarRepository`. The separate timetables screen is a placeholder.

The `Commitment` model contains `id`, `title`, `dateTime`, `location` and `courseId`. The repository creates in-memory sample commitments for `GII_1` and `GII_2`, using dates relative to `DateTime.now()` when the repository is constructed. It simulates a short data-loading delay. It does not persist edits or calculate weekly recurrence.

## Selection rule

`CalendarViewModel.getNextCommitment`:

1. Retrieves commitments matching the requested course ID.
2. Keeps only dates strictly after the reference time (`isAfter`); an exact match is excluded.
3. Sorts the remaining commitments by date ascending.
4. Returns the first commitment, or `null` if none remain.

The reference time defaults to now and can be supplied explicitly in tests. The screen shows a loading indicator, the next title/date/location, or an empty-state message.

## Course selection and current limitations

The screen defaults to `GII_1`. Its dropdown selects first-year, second-year or `SIN_EVENTOS` (an empty demo course). Home currently passes no user course.

Accounts store academic information as text and do not provide the structured `user.courseId` assumed by the original documentation. Connecting course selection to a signed-in profile remains pending. Calendar is currently accessible from Home for guests as well.

The current sample subjects are Fundamentos de Programación and Álgebra Lineal for `GII_1`, and Estructura de Datos and Sistemas Operativos for `GII_2`.

CU-C2–CU-C6 (full calendar, editing, sharing, meeting scheduling and friend-location lookup), and adding saved events to calendar, are not implemented by this next-commitment screen.

## Verification

From `npi/`:

```bash
fvm flutter test test/calendar_next_commitment_test.dart
```

Existing tests cover selection of the next commitment, isolation between courses and an empty result at a future reference time. They do not verify integration with user profiles or full calendar functionality.

Manually open `Horarios`, switch between both sample courses and select `Sin compromisos`. Check the loading, populated and empty states and the displayed title, date and location.
