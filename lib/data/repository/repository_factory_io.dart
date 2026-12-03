import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

import 'app_repository.dart';
import 'sqlite_repository.dart';

AppRepository createPlatformRepository() {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  return SqliteRepository();
}
