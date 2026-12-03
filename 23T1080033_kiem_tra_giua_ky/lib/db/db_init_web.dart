import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Trên Chrome, SQLite chạy bằng WebAssembly (lưu trong IndexedDB của trình duyệt).
void initDatabase() {
  databaseFactory = databaseFactoryFfiWebNoWebWorker;
}
