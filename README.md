# Afnan Software — Starter Project

This is the initial Flutter application foundation for Afnan Software.

## Targets
- Windows desktop (Windows 10 Pro 64-bit)
- iOS
- Android (planned)

## Included in this starter
- Afnan Software brand direction (navy / blue / gold)
- Dark and Light theme switch
- Responsive desktop sidebar and mobile bottom navigation
- Dashboard shell
- Sales invoice screen shell
- Demo figures only — no production accounting or database is connected yet

## Build prerequisites
Install Flutter SDK and the platform toolchains. For Windows builds, use Visual Studio with the
"Desktop development with C++" workload. For iOS builds/signing, use macOS with Xcode.

Run:
```bash
flutter create . --platforms=windows,ios,android
flutter pub get
flutter run -d windows
```

iOS build:
```bash
flutter build ios
```
Run iOS commands on macOS with Xcode installed.

## Important
This is a UI/application starter, not a production-ready ERP. Before live business use, implement
and test authentication, tenant isolation, database schema, API, accounting posting, stock locking,
offline sync, backups, audit logs, migrations, permissions, and automated tests.
