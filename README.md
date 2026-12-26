# rvc_moblile_application

A new Flutter project.

## Chạy Flutter với danh mục bài học

Khởi động API Node.js trong `shadowing-backend`. Từ thư mục Flutter, chạy:

```sh
flutter run --dart-define-from-file=.dart_tool/shadow-local.json
```

File JSON cục bộ có hai trường: `SHADOW_API_URL` là địa chỉ gốc của backend và `SHADOW_API_KEY` là API key dành cho mobile. iOS Simulator dùng `http://127.0.0.1:3000`; Android Emulator dùng `http://10.0.2.2:3000`. Trên điện thoại, dùng địa chỉ LAN của máy chạy backend hoặc API HTTPS đã triển khai. Khóa server Supabase chỉ nằm ở backend.

Chạy `flutter test` cho bộ test cục bộ. Để kiểm tra với dữ liệu thật, chạy `flutter test integration_test/live_lessons_test.dart -d <device-id> --dart-define-from-file=.dart_tool/shadow-local.json` khi backend đang chạy.
