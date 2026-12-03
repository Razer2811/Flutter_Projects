# kiem_tra_giua_ky - Quản lý chi tiêu cá nhân (Flutter + SQLite)

Chạy được trên: Android, iOS, Chrome (Web), Linux, Windows, macOS.
Đường dẫn dự án: D:\ApplicationProjects\kiem_tra_giua_ky

## Cài đặt (làm 1 lần)
Mở thư mục trong VS Code (File > Open Folder), rồi chạy trong Terminal:

    flutter create .
    flutter pub get
    dart run sqflite_common_ffi_web:setup

(hoặc double-click `setup.bat` trên Windows / chạy `./setup.sh` trên Linux, macOS)

- `flutter create .`  : sinh các thư mục android/ios/web/linux/windows còn thiếu, KHÔNG ghi đè lib/ và pubspec.yaml.
- `sqflite_common_ffi_web:setup` : chép sqlite3.wasm vào web/ để chạy SQLite trên Chrome.

## Chạy
Chọn thiết bị ở góc phải dưới VS Code (Chrome / Linux / Android emulator ...) rồi nhấn F5.
Hoặc: `flutter run -d chrome`, `flutter run -d linux`, `flutter run -d android`

## Lưu ý riêng cho Linux
Cần cài thư viện SQLite hệ thống:

    sudo apt install libsqlite3-dev

## Nếu `flutter pub get` báo xung đột phiên bản
Chạy: `flutter pub upgrade --major-versions`
