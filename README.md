# أهدافي (Ahdafi)

Personal goal management app (Flutter, Android). See `docs/SRS.md`.

## First-time setup
This repository contains the Dart sources only. Generate the Android runner once, then verify:

```bash
./tool/verify.sh
```

(It runs `flutter create --platforms=android .` if `android/` is missing, then `flutter pub get`, `flutter analyze`, `flutter test` and `flutter build apk --debug`.)
