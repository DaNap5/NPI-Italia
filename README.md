# NPI-MV

Flutter Android application for the NPI course at the University of Granada, focused on ETSIIT events, academic commitments and orientation. This repository contains the mobile application; the companion kiosk application lives in [NPI-PC](https://github.com/NPI-UGR-International/NPI-PC).

The application currently uses bundled sample data and local device storage. See [feature status](npi/doc/FEATURES.md) for implemented functionality and planned work.

## Quick start

Install [FVM](https://fvm.app/documentation/getting-started/installation) and configure an Android device or emulator using the [setup guide](npi/doc/SETUP.md). From the repository root:

```bash
fvm install
cd npi
fvm flutter pub get
fvm flutter doctor
fvm flutter devices
fvm flutter run
```

The root `.fvmrc` selects the `stable` channel, rather than an exact Flutter version. The Dart SDK constraint is declared in [pubspec.yaml](npi/pubspec.yaml). The application entry point is `npi/lib/main.dart`.

## Repository map

```text
npi/
  lib/
    main.dart       Application startup and session restoration
    ui/             Screens, widgets and viewmodels grouped by feature
    data/           Repositories and platform services
    domain/         Shared models and space for complex domain logic
  assets/           Bundled event CSV files
  test/             Logic and widget tests
  doc/              Project documentation
```

## Documentation

- [Setup and troubleshooting](npi/doc/SETUP.md)
- [Architecture, navigation and storage](npi/doc/DESIGN.md)
- [Feature status and use cases](npi/doc/FEATURES.md)
- [Events and sharing](npi/doc/features/events.md)
- [Calendar and next commitment](npi/doc/features/calendar.md)
- [Orientation and location](npi/doc/features/orientation.md)
- [Contributing and validation](CONTRIBUTING.md)

Repository documentation describes the current implementation. Confluence retains product discussions and team agreements; the relevant pages are linked from the guides. Proposals there do not imply that a feature is implemented.
