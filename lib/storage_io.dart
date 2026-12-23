import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'storage.dart';

Storage makeStorage() => _FileStorage();

class _FileStorage implements Storage {
  File? _file;

  Future<File> _target() async {
    if (_file != null) return _file!;
    final Directory dir = await getApplicationDocumentsDirectory();
    _file = File('${dir.path}/tamreen.json');
    return _file!;
  }

  @override
  Future<String?> read() async {
    final File f = await _target();
    if (!await f.exists()) return null;
    return f.readAsString();
  }

  @override
  Future<void> write(String data) async {
    final File f = await _target();
    await f.writeAsString(data, flush: true);
  }

  @override
  Future<String> savePhoto(String sourcePath) async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final Directory photos = Directory('${dir.path}/photos');
    if (!await photos.exists()) await photos.create(recursive: true);
    final String name =
        'p${DateTime.now().millisecondsSinceEpoch}${sourcePath.split('.').last}';
    final String dest = '${photos.path}/$name';
    await File(sourcePath).copy(dest);
    return dest;
  }

  @override
  Future<void> deleteFile(String path) async {
    try {
      final File f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}
