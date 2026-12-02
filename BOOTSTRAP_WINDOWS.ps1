$ErrorActionPreference = 'Stop'
flutter --version
flutter config --enable-windows-desktop
# Adds only the missing Windows runner/platform files to this fresh Flutter package.
flutter create --platforms=windows --project-name playhub_manager .
flutter pub get
flutter analyze
flutter test
flutter build windows --release
