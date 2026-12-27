<p align="center">
  <img src="assets/logo.svg" alt="Iponna logo" width="96" height="96">
</p>

<h1 align="center">Iponna</h1>

<p align="center"><strong>A private, offline budget tracker for your savings goals.</strong> Named after <em>ipon</em>, the Filipino word for saving up.</p>

Iponna is a Flutter app that helps you track every peso across your wallets, keep spending inside your monthly and per-category budgets, and watch your savings goals grow, without an account, a cloud, or an internet connection.

**Download:** grab the latest APK and web build from [Releases](https://github.com/Saintzycode/Iponna/releases).

**Launch video:** [iponna-launch.mp4](https://github.com/Saintzycode/Iponna/releases/download/v1.0.0/iponna-launch.mp4) — built with [HyperFrames](https://hyperframes.heygen.com); the editable project is in [`hyperframes/`](hyperframes/).

[![License: MIT](https://img.shields.io/badge/License-MIT-E3A557.svg)](LICENSE)
![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-Android%20%C2%B7%20iOS%20%C2%B7%20Web-4C453B)
![Data](https://img.shields.io/badge/data-local--only-9CC7A5)

## Features

- **Wallets that hold their own balance.** Track cash, bank accounts, and e-wallets separately, add or remove wallets, and move money between them with transfers.
- **Quick expense and income entry.** A built-in amount keypad, categories, dates, and wallet selection make logging a transaction a few taps.
- **Monthly and per-category budgets.** Set one overall budget and limits for the categories you care about, with progress bars, remaining amounts, and days left in the month.
- **Savings goals.** Give each goal a target and set money aside as you go; Iponna shows progress across all goals and marks the ones you've completed.
- **Insights.** See where your money goes by week, month, or year, with daily spending charts, per-category breakdowns, and a look back at past months.
- **Helpful alerts.** In-app notifications warn you when a budget or category is near its limit or over it, when a goal is reached or almost there, and when it's been a while since your last backup.
- **App lock.** Protect your ledger with your device passcode or biometrics.
- **Backup and restore.** Export your whole ledger to a JSON file and restore it on the same or a new device.
- **Yours alone.** Everything is stored on your device in a local SQLite database (Drift). No sign-up, no tracking, no network calls.

## Tech stack

- [Flutter](https://flutter.dev) with [Material UI](https://pub.dev/packages/material_ui) widgets
- [Riverpod](https://riverpod.dev) for state management
- [Drift](https://drift.sqldrifts.com) (SQLite) for local persistence, plus `shared_preferences` for settings
- `local_auth`, `flutter_local_notifications`, `file_picker`, and `google_fonts`
- Prices are shown in Philippine pesos (₱) using DM Sans and JetBrains Mono

## Getting started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) SDK matching the Dart constraint in `pubspec.yaml` (`^3.15.0-220.0.dev`)
- A connected device, emulator, or browser for web

### Run it

```bash
flutter pub get
flutter run
```

### Run the tests

```bash
flutter test
```

### Build

```bash
# Android
flutter build apk

# Web
flutter build web

# iOS (macOS only)
flutter build ios
```

If you change Drift tables, regenerate the database code with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Contributing

Contributions are welcome! Open an issue to report a bug or suggest a feature, or fork the repo and send a pull request.

- Never push directly to `main`; create a branch for each change (for example `feat/goal-templates`, `fix/transfer-rounding`, or `chore/readme`).
- Keep each branch focused on one change, run `flutter test`, and open a pull request into `main`.

## License

Iponna is open source under the [MIT License](LICENSE). Use it, study it, modify it, and share it freely.
