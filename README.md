# PlayHub Manager (clean-room project)

A new Flutter project directory created independently. No source from the previous repository was copied or imported.

## Reference baseline

- `docs/playhub-srs-v12.docx` — provided SRS v1.2.
- `docs/PlayHub Manager DFD (1).html` — provided DFD v1.2.
- SRS uses Arabic RTL, Egyptian pounds, local SQLite, Flutter/Dart/Riverpod and Dark Gaming Glass. A Partition is exactly one room with one PlayStation device.

## Build on Windows

Install Flutter **3.24.0** and Visual Studio 2022 with the Desktop development with C++ workload, then:

```powershell
flutter config --enable-windows-desktop
flutter pub get
flutter analyze
flutter test
flutter build windows --release
```

The Windows 2022 GitHub Actions workflow runs these checks and compiles the Inno Setup installer. No code was pushed to a repository.

## First launch

1. Create an administrator password (minimum 10 characters, confirmation required). There is no embedded admin password.
2. Choose the initial number of rooms/devices (default 4) and set the base hourly rate. The price is intentionally not prefilled with an invented amount.
3. The owner enters the local dashboard. Create cashier/manager accounts in the protected settings; temporary employee passwords force a change on first login.
4. Add products in the four fixed categories and then add products to sessions from the menu.

Database file is stored under the Windows app-support directory as `playhub_manager.sqlite`. The application never requires network access for business operations.

## Implemented in this code drop

- Fresh Flutter Windows project and Riverpod entry point.
- SQLite initialization, foreign keys, WAL, schema/migration entry point and local tables for the SRS data domains.
- First-run owner password, Argon2id salted password derivation, employee first-login password change, failed-login counter/temporary lock.
- Partition setup, admin-only partition maintenance, audit entries and session-on-partition uniqueness.
- Admin-managed products and fixed categories; price snapshots in order items.
- Pay-as-you-play and VIP room classification, elapsed-time billing, pause/resume timestamps, invoice/payment transaction, dashboard, live session sheet and menu ordering.
- Daily dashboard/report view, diagnostics table, integrity-checked backup and restore flow.
- Windows 2022 CI workflow pinned to Flutter 3.24.0 and Inno Setup installer definition.

## Important delivery status

This is **not yet an acceptance-complete SRS v1.2 release**. The source tree is an initial functional foundation, not a finished implementation of every SRS screen. In particular, full Fixed Duration/Open/Package session workflows, employee permission matrix, cash drawer and shift close reconciliation, complete customer/prepaid/loyalty flows, tournament operations, inventory stock movements and reorder alerts, controller maintenance workflows, full business-insight and break-even reports, CSV/PDF export, customer-display mode, keyboard shortcuts, complete two-direction staggered scroll animations and final performance acceptance are still outstanding. Some schema tables are present to support those domains; that does not mean their workflows are complete. Do not use this build as a live cash-register release until those are implemented and tested.

## Verification honesty

The current authoring environment did not have the Flutter SDK installed (`flutter` executable unavailable). Therefore `flutter test`, `flutter analyze` and `flutter build windows --release` were **not run locally** and no passing result is claimed. The committed workflow is configured to run them on `windows-2022`. Fix any CI-reported issues before operational use.
