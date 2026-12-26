# Shadowing Practice

Ứng dụng Flutter luyện nói tiếng Anh theo kỹ thuật Shadowing (`com.manhcopc.echo`).

## Kết nối API Cloudflare Workers

Mặc định app trỏ tới Cloudflare Worker production:

- **Base URL:** `https://shadowing-practice-api.manhcopc.workers.dev`
- **File cấu hình cục bộ (không commit):** `.dart_tool/shadow-local.json` chứa `SHADOW_API_URL` và `SHADOW_API_KEY`.

Chạy app trên Simulator hoặc iPhone thật:

```sh
flutter run --dart-define-from-file=.dart_tool/shadow-local.json
```

*(Hoặc bấm **F5 / Run** trong VS Code với cấu hình có sẵn tại `.vscode/launch.json`.)*

## Kiểm thử & Build

```sh
# Unit & widget tests cục bộ
flutter test

# Integration test với Cloudflare Worker API & WAV thật trên thiết bị
flutter test integration_test/live_lessons_test.dart -d <device-id> --dart-define-from-file=.dart_tool/shadow-local.json

# Build iOS IPA cho TestFlight / App Store
flutter build ipa --release --dart-define-from-file=.dart_tool/shadow-local.json
```
