import 'storage.dart';

Storage makeStorage() => _MemoryStorage();

class _MemoryStorage implements Storage {
  String? _data;

  @override
  Future<String?> read() async => _data;

  @override
  Future<void> write(String data) async {
    _data = data;
  }

  @override
  Future<String> savePhoto(String sourcePath) async => sourcePath;

  @override
  Future<void> deleteFile(String path) async {}
}
