final Map<String, String> _mem = {};

class KvStore {
  Future<String?> read(String key) async => _mem[key];
  Future<void> write(String key, String value) async => _mem[key] = value;
  Future<void> delete(String key) async => _mem.remove(key);
}

/// Penanda sesi: hidup selama aplikasi berjalan, hilang saat aplikasi ditutup.
class SessionFlag {
  static final _m = <String, bool>{};
  static bool get(String key) => _m[key] ?? false;
  static void set(String key, bool v) => _m[key] = v;
}
