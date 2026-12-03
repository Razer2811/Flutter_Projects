// Chọn file phù hợp theo nền tảng khi biên dịch:
//  - Web (Chrome)        -> db_init_web.dart
//  - Android/iOS/Linux.. -> db_init_io.dart
export 'db_init_stub.dart'
    if (dart.library.html) 'db_init_web.dart'
    if (dart.library.io) 'db_init_io.dart';
