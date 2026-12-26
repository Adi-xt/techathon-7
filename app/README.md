# JalSaakshi Flutter App

Flutter rebuild of the JalSaakshi water sample handover app (EY Techathon 7.0, Mission 2), built in dependency order against `techathon-7` commit `8da45cd`.

## Architecture
- **Domain (`lib/domain/`)**: Pure Dart rules core (`protocol.dart`, `intake.dart`, `matcher.dart`, `state_engine.dart`, `speech_parser.dart`, `models.dart`). Sample and batch states are derived from append-only history, never stored as mutable flags.
- **Storage (`lib/storage/`)**: SQLite via Drift (`database.dart`, `repository.dart`) with 7 append-only tables, a partial unique active-check index, immutable expected-pair trigger, schema v1 → v2 migration, and transactional writes.
- **Platform (`lib/platform/`)**: Swappable interfaces for photo gate (`TrainedPhotoGate` + `LocalPhotoGate`), code reader (`MlKitCodeReader` on Android, `TrainedTagReader` neural OCR everywhere, `WebTesseractReader` fallback on Web), speech (`WebSpeechPort` Whisper/Vosk on Web, Android device speech recognition, `FlutterTtsPort`), local notifications (`LocalAlertPort`), and share sheet (`PlatformSharePort`).
- **Services (`lib/services/`)**: Capture pipeline, SHA-256 tamper-checked JSON case-file export/import (`handover_service.dart`), deterministic PDF report (`report_service.dart`), and demo seeder (`seed_service.dart`).

## Android voice notes
Select English or हिन्दी before tapping **Record voice note**. The app opens the phone's speech input provider and puts its transcript in the editable field note. Verify the source and bottle number before continuing. Cancel to keep the current note, or type it if speech input is unavailable. The installed speech provider and its language packs determine whether recognition works offline. Test both languages on the demo phone.

## Models & Reports
- **Photo Gate (`PhotoGateMLP-v3-Real`)**: 16-feature 32×16 ReLU MLP (`assets/models/photo_gate_model.json`), evaluated in `tool/evaluate_gate.dart` → `assets/gate-report.txt`.
- **Tag Neural OCR (`TagCharMLP-v3-Real`)**: 128×64 ReLU MLP + 2D connected-component & valley splitter (`assets/models/tag_ocr_model.json`), evaluated in `tool/evaluate_reader.dart` → `assets/reader-report.txt`.

## Verification
```bash
flutter analyze --no-fatal-infos
flutter test
dart run tool/evaluate_gate.dart
dart run tool/evaluate_reader.dart
flutter build web --web-content-hash --no-web-resources-cdn --no-wasm-dry-run
```

## Browser offline setup

Build with the flags above and serve `build/web` at the origin root over HTTPS or localhost. Open the app online and wait for **Offline ready** before disconnecting. The initial download includes the app, renderer, database runtime, OCR and speech models, so allow roughly 165 MB of browser storage. If an update is ready, close all open JalSaakshi tabs before reopening the app. Clearing site data or browser storage eviction can remove the offline copy and the device's saved cases.

To verify, open the Network tab in browser developer tools, set it to **Offline**, and reload. The field desk and previously saved local cases should still open. Use the same browser profile and origin for both visits.

## Security, Encryption & Scope Disclosures
- **Local storage & encryption**: All batches, samples, captures, readings, checks, and decisions live in a local SQLite database on the device (or browser WASM/IndexedDB on web). Database-level SQLCipher encryption is an open decision pending field requirements; note that even with SQLCipher, the key resides on the same phone, so the device lock screen is the primary access boundary. Anyone with unlocked access to the device can open both Field and Lab views.
- **Tamper detection**: Every captured photo is SHA-256 hashed at capture and verified on case-file import; modified bytes fail loudly. Exported case JSON and printed PDF reports are unencrypted copies — transfer only to authorized reviewers.
- **Water safety**: JalSaakshi compares printed bottle (`B-`) and removable label (`S-`) codes. It cannot test water quality or certify water safety.
