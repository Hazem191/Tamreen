# تَمرين — Tamreen

مدربك وسجلك الرياضي الشخصي. تطبيق أندرويد أوفلاين بالكامل: برامج تدريب، تسجيل
التمارين والأوزان والمجموعات مع مؤقت راحة، سجل كامل للحصص، تطور القوة والأرقام
القياسية، قياسات الجسم والصور الدورية، وتقارير أسبوعية وشهرية.

Your coach and training log. Fully offline Android app: programs, set logging with a
rest timer, session history, strength progress and personal records, body
measurements and progress photos, weekly and monthly reports.

## Build

```bash
flutter pub get
flutter build apk --release --target-platform android-arm,android-arm64
```

Release signing needs `android/key.properties` (not in this archive):

```
storePassword=...
keyPassword=...
keyAlias=tamreen
storeFile=/absolute/path/to/tamreen-release.jks
```

## Structure

- `lib/models.dart` — data model, all JSON-serialisable
- `lib/store.dart` — single store, persistence, derived stats and records
- `lib/exercise_db.dart`, `lib/db/` — the built-in exercise library and starter programs
- `lib/screens/` — home, workout, programs, exercise library, progress, body, history, reports, settings
- `lib/i18n.dart` — Arabic-first strings with the English toggle written next to each one

## Notes

- minSdk 21, targetSdk 35, no network permission, no account, no server.
- All data lives in one JSON file in the app's documents folder; backup and restore
  in Settings copies that file out and back in.
