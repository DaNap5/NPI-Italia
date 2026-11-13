# Development setup

[Back to README](../../README.md)

## Prerequisites

- Git and [FVM](https://fvm.app/documentation/getting-started/installation), available on your shell's `PATH`.
- An editor with Dart/Flutter support, such as VS Code with the Flutter extension.
- Android SDK tooling and an Android device or emulator. Android is the project target; generated folders for other platforms do not establish feature compatibility.

Use the official FVM installation instructions for Linux or Windows. Open a new terminal after updating `PATH`, and check installation with `fvm --version`.

## Install project dependencies

From the repository root:

```bash
fvm install
cd npi
fvm flutter pub get
fvm flutter --version
fvm flutter doctor -v
```

FVM selects Flutter using the root `.fvmrc`. It currently contains `stable`, so installations at different times can resolve to different releases. Record the Flutter version when reporting environment problems. Pinning a specific release would require a separate team decision.

Run package, analysis, test and launch commands from `npi/`, where `pubspec.yaml` lives. `lib/main_development.dart` and `lib/main_staging.dart` are empty placeholders, not working entry points.

## Android tooling

Follow the [official Android setup guide](https://docs.flutter.dev/platform-integration/android/setup) for your host operating system. Android Studio's SDK Manager can install the SDK, command-line tools and platform tools; use `flutter doctor` to identify missing components rather than copying a fixed SDK/build-tools version from another machine.

From `npi/`, review the Android SDK licences and inspect devices:

```bash
fvm flutter doctor --android-licenses
fvm flutter devices
```

For a physical device, enable Developer options and USB debugging, connect it by USB and accept the debugging authorisation on the device. Manufacturer-specific menu paths vary. Alternatively, start an Android emulator.

Launch the application:

```bash
fvm flutter run
```

If multiple devices are listed, use `fvm flutter run -d <device-id>`, replacing the placeholder with an ID from `fvm flutter devices`.

## Troubleshooting

- **FVM not found:** check its installation directory is on `PATH`, then restart the terminal.
- **SDK constraint failure:** compare `fvm flutter --version` with the Dart constraint in `pubspec.yaml`. Do not change project constraints solely to bypass a local installation issue.
- **Android command-line tools or licences missing:** install the components through SDK Manager, then run the licence and doctor commands again. See [Flutter installation troubleshooting](https://docs.flutter.dev/install/troubleshoot).
- **No device detected:** check the emulator is running, or the phone has authorised USB debugging. Linux USB permissions may require host-specific configuration.
- **Editor uses a different SDK:** open the repository root and check the configured SDK resolves to the FVM installation. The existing VS Code setting points to `.fvm/versions/stable`.
- **CMake reports that `armeabi` is unsupported while building `jni`:** the project's Android Gradle configuration limits that plugin's native build to Flutter's supported ABIs. If this error recurs, confirm the current `npi/android/build.gradle.kts` is present and run the build through FVM. The SDK XML version warning alone does not cause this CMake failure.
- **Location check opens the manual choice:** enable device location and grant the app foreground location permission. An emulator needs a configured simulated position. The app requests a current position for up to 15 seconds. If Android grants only approximate location and its accuracy overlaps the 750 m near/far boundary, the app asks the user to choose their location manually. See [UX prototype](UX_PROTOTYPE.md).

To diagnose a location decision on Android, run `fvm flutter run -d <device-id>` from `npi/`, repeat the route, and look for `[Location]` in the console. Debug builds log permission state, measured distance, accuracy, the 750 m threshold, and the reason for a manual fallback. They do not log device coordinates.

## Optional Linux desktop tooling

If working on the Linux target, follow the [official Linux setup guide](https://docs.flutter.dev/platform-integration/linux/setup) and resolve the Linux toolchain diagnostics reported by `fvm flutter doctor -v`. Building on desktop does not replace Android checks for location and native sharing.
