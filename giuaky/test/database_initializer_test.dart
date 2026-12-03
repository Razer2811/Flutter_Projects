import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:giuaky/data/database_initializer_stub.dart'
    if (dart.library.io) 'package:giuaky/data/database_initializer_io.dart'
    as initializer;

void main() {
  test('desktop initializes the SQLite FFI factory', () async {
    if (!Platform.isWindows && !Platform.isLinux && !Platform.isMacOS) return;

    await initializer.initializeDatabaseFactory();

    expect(databaseFactory, same(databaseFactoryFfi));
    expect(sqflite.databaseFactory, same(databaseFactoryFfi));
  });
}
