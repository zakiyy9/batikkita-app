import 'dart:io';

import 'package:path_provider/path_provider.dart';

final Map<String, String> _fallback = {};

class KvStore {
  Directory? _dir;
  bool _failed = false;

  Future<File?> _file(String key) async {
    if (_failed) return null;
    try {
      _dir ??= await getApplicationDocumentsDirectory();
      return File('${_dir!.path}/batikkita_$key.json');
    } catch (_) {
      _failed = true; // mis. saat pengujian tanpa plugin
      return null;
    }
  }

  Future<String?> read(String key) async {
    final f = await _file(key);
    if (f == null) return _fallback[key];
    try {
      return await f.exists() ? await f.readAsString() : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String key, String value) async {
    final f = await _file(key);
    if (f == null) {
      _fallback[key] = value;
      return;
    }
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(value, flush: true);
    await tmp.rename(f.path);
  }

  Future<void> delete(String key) async {
    final f = await _file(key);
    if (f == null) {
      _fallback.remove(key);
      return;
    }
    if (await f.exists()) await f.delete();
  }
}

/// Penanda sesi: hidup selama aplikasi berjalan, hilang saat aplikasi ditutup.
class SessionFlag {
  static final _m = <String, bool>{};
  static bool get(String key) => _m[key] ?? false;
  static void set(String key, bool v) => _m[key] = v;
}
