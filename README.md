# NPI-MV

Flutter Android application for the NPI course at the University of Granada, focused on ETSIIT events, academic commitments and orientation. This repository contains the mobile application; the companion kiosk application lives in [NPI-PC](https://github.com/NPI-UGR-International/NPI-PC).

The application currently uses bundled sample data and local device storage. On first launch, the app presents language selection followed by the credentials choice before entering the single schedule-based Home screen; subsequent launches open Home directly. The [UX prototype guide](npi/doc/UX_PROTOTYPE.md) records the agreed redesign and the current scope of implementation.

## Quick start

Install [FVM](https://fvm.app/documentation/getting-started/installation) and configure an Android device or emulator using the [setup guide](npi/doc/SETUP.md). From the repository root:

```bash
fvm install
cd npi
fvm flutter pub get
fvm flutter doctor
fvm flutter devices
fvm flutter run