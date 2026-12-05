#!/usr/bin/env bash
# Phase 1 verification. Run from the project root.
set -euo pipefail

if [ ! -d android ]; then
  flutter create --platforms=android --org com.ahdafi --project-name ahdafi .
fi

flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --debug
