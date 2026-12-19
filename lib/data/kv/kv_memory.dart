final Map<String, String> _mem = {};

class KvStore {
  Future<String?> read(String key) async => _mem[key];
  Future<void> write(String key, String value) async => _mem[key] = value;
  Future<void> delete(String key) async => _mem.remove(key);
}
