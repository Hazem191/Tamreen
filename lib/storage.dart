/// Platform-neutral persistence hook. The Android build writes one JSON file in
/// the app's documents folder; the web build used for screenshots keeps state in
/// memory only.
library;

import 'storage_stub.dart'
    if (dart.library.io) 'storage_io.dart'
    if (dart.library.html) 'storage_web.dart';

abstract class Storage {
  Future<String?> read();
  Future<void> write(String data);
  Future<String> savePhoto(String sourcePath);
  Future<void> deleteFile(String path);
}

Storage createStorage() => makeStorage();
