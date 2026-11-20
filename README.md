# NPI-MV

Flutter Android application for the NPI course at the University of Granada, focused on ETSIIT events, academic commitments and orientation. This repository contains the mobile application; the companion kiosk application lives in [NPI-PC](https://github.com/NPI-UGR-International/NPI-PC).

The application currently uses bundled sample data and local device storage. On first launch, the app presents language selection followed by the credentials choice before entering the single schedule-based Home screen; subsequent launches open Home directly.

The shared `QrScannerScreen` manages the camera directly with `mobile_scanner` and returns the first nonblank QR text, or `null` on cancellation. `SignInViewModel` stores that text as a local username without validating university credentials. Directions uses the same scanner and accepts any result as the simulated classroom 2.7 origin. QR scanning has no separate repository, service or result model.

The event catalogue displays information on its cards; there is no separate event detail screen or event sharing. Saved events appear on Home, and discarded events remain accessible from the catalogue.

## Quick start

Install [FVM](https://fvm.app/documentation/getting-started/installation) and configure an Android device or emulator. From the repository root:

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

The [architecture guide](npi/doc/ARCHITECTURE.md) describes the implemented responsibilities and contracts; the [refactor plan](npi/doc/REFACTOR_PLAN.md) records the migration and validation status.

```text
npi/
  lib/
    main.dart       Application entry point
    app.dart        Shared dependencies, session restoration and initial screen
    auth/           Mock sign-in and shared SessionState
    home/           Schedule and saved events
    events/         Catalogue, discovery and discarded-event recovery
    orientation/    Maps, directions and LocationClient
    qr/             Shared camera screen
    miscellaneous/  Faculty service catalogue
    storage/        Concrete LocalStore for existing preferences
    input/          Mobile motion capture and gesture recognition
  assets/           Bundled event CSV files
  test/             Logic and widget tests
  doc/              Project documentation
```

## Documentation

- [Guía de arquitectura para el equipo: organización, responsabilidades y ejemplos de uso](npi/doc/GUIA_ARQUITECTURA.md) — explicación práctica en español.
- [Agreed architecture and implementation contracts](npi/doc/ARCHITECTURE.md)
- [Refactor packages, dependencies and validation](npi/doc/REFACTOR_PLAN.md)

The app shares one LocalStore, EventCatalog and SessionState through constructors. Screens own their viewmodels and temporary device resources. There is no global repository/service/domain hierarchy. Android camera, GPS and motion behavior still require device validation after the refactor.
