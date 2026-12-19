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
