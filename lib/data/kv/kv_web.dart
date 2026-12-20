import 'package:web/web.dart' as web;

class KvStore {
  Future<String?> read(String key) async {
    try {
      return web.window.localStorage.getItem('batikkita_$key');
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String key, String value) async {
    try {
      web.window.localStorage.setItem('batikkita_$key', value);
    } catch (_) {}
  }

  Future<void> delete(String key) async {
    try {
      web.window.localStorage.removeItem('batikkita_$key');
    } catch (_) {}
  }
}

/// Penanda sesi: bertahan saat halaman di-refresh, hilang saat tab/aplikasi ditutup.
class SessionFlag {
  static bool get(String key) {
    try {
      return web.window.sessionStorage.getItem('batikkita_$key') == '1';
    } catch (_) {
      return false;
    }
  }

  static void set(String key, bool v) {
    try {
      v ? web.window.sessionStorage.setItem('batikkita_$key', '1') : web.window.sessionStorage.removeItem('batikkita_$key');
    } catch (_) {}
  }
}
