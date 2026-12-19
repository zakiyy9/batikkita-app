import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../util/format.dart';
import 'kv_store.dart';
import 'models.dart';

class BackendException implements Exception {
  BackendException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Semua tabel yang dimuat aplikasi.
const kTables = [
  'stores', 'products', 'reviews', 'favorites', 'addresses', 'orders', 'order_items', 'cash_sales',
  'finance_entries', 'promos', 'partnerships', 'forum_topics', 'forum_replies', 'messages', 'notifications',
];

/// Kunci baris tiap tabel (untuk upsert & hapus).
const kKeys = {'favorites': ['user_id', 'product_id']};

abstract class Backend {
  bool get isRemote;
  String get label;
  Future<AppUser?> restore();
  Future<AppUser> signIn(String email, String password);
  Future<AppUser> signUp({required String nama, required String email, required String telepon, required String password});
  Future<void> signOut();
  Future<void> resetPassword(String email);
  Future<void> updateProfile(AppUser user);
  Future<Map<String, List<JsonMap>>> loadAll(AppUser? user);
  Future<void> upsert(String table, JsonMap row);
  Future<void> remove(String table, JsonMap match);

  /// Mengurangi stok (positif) atau mengembalikan stok (negatif).
  Future<void> changeStock(String productId, String ukuran, int jumlah);

  /// Mengambil alih toko contoh bernama sama, atau membuat toko baru. Mengembalikan id toko.
  Future<String> claimStore(String id, String nama, String lokasi, String userId);
}

Future<JsonMap> loadSeed() async => jsonDecode(await rootBundle.loadString('assets/data/seed.json')) as JsonMap;

// ---------------------------------------------------------------------------
// Mode demo: semua data tersimpan di perangkat. Dipakai bila Supabase belum
// diatur, sehingga aplikasi tetap bisa dicoba penuh (juga untuk juri).
// ---------------------------------------------------------------------------
class LocalBackend implements Backend {
  LocalBackend([KvStore? kv]) : _kv = kv ?? KvStore();
  final KvStore _kv;
  Map<String, List<JsonMap>> _db = {};
  bool _ready = false;
  static const _version = 1;

  @override
  bool get isRemote => false;
  @override
  String get label => 'Mode demo (data di perangkat)';

  Future<void> _ensure() async {
    if (_ready) return;
    final raw = await _kv.read('db');
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as JsonMap;
        if (m['_v'] == _version) {
          _db = (m['tables'] as Map).map((k, v) => MapEntry(k as String, (v as List).map((e) => Map<String, dynamic>.from(e as Map)).toList()));
          _ready = true;
          return;
        }
      } catch (_) {}
    }
    await _seed();
    _ready = true;
  }

  Future<void> _seed() async {
    final seed = await loadSeed();
    _db = {for (final t in kTables) t: <JsonMap>[]};
    _db['_users'] = [
      {'id': 'demo-zaki', 'email': 'zaki@batikkita.id', 'nama': 'Faisal Zakiy', 'telepon': '081200002026', 'pass': 'batik123'},
      {'id': 'demo-rifki', 'email': 'rifki@batikkita.id', 'nama': 'M. Rifki Herlan', 'telepon': '081311112026', 'pass': 'batik123'},
    ];
    for (final t in ['stores', 'products', 'reviews', 'forum_topics', 'forum_replies']) {
      _db[t] = (seed[t] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    for (final s in _db['stores']!) {
      if (s['id'] == 'toko-zaki') s['owner_id'] = 'demo-zaki';
    }
    _db['addresses']!.add({
      'id': 'alm-demo', 'user_id': 'demo-rifki', 'label': 'Rumah', 'penerima': 'M. Rifki Herlan', 'telepon': '081311112026',
      'alamat': 'Jl. Raya Perjuangan No. 81, Bekasi Utara', 'kota': 'Bekasi', 'utama': true,
    });
    await _save();
  }

  Future<void> _save() async => _kv.write('db', jsonEncode({'_v': _version, 'tables': _db}));

  Future<void> reset() async {
    await _kv.delete('db');
    _ready = false;
  }

  AppUser _user(JsonMap u) => AppUser(id: u['id'] as String, email: u['email'] as String, nama: (u['nama'] ?? '') as String, telepon: (u['telepon'] ?? '') as String);

  @override
  Future<AppUser?> restore() async {
    await _ensure();
    final id = await _kv.read('session');
    if (id == null) return null;
    final u = _db['_users']!.where((e) => e['id'] == id).firstOrNull;
    return u == null ? null : _user(u);
  }

  @override
  Future<AppUser> signIn(String email, String password) async {
    await _ensure();
    final e = email.trim().toLowerCase();
    final u = _db['_users']!.where((x) => (x['email'] as String).toLowerCase() == e || x['telepon'] == e).firstOrNull;
    if (u == null || u['pass'] != password) throw BackendException('Surel atau kata sandi salah.');
    await _kv.write('session', u['id'] as String);
    return _user(u);
  }

  @override
  Future<AppUser> signUp({required String nama, required String email, required String telepon, required String password}) async {
    await _ensure();
    final e = email.trim().toLowerCase();
    if (_db['_users']!.any((x) => (x['email'] as String).toLowerCase() == e)) {
      throw BackendException('Surel ini sudah terdaftar. Silakan masuk.');
    }
    final u = {'id': newId('usr'), 'email': e, 'nama': nama.trim(), 'telepon': telepon.trim(), 'pass': password};
    _db['_users']!.add(u);
    await _save();
    await _kv.write('session', u['id']!);
    return _user(u);
  }

  @override
  Future<void> signOut() => _kv.delete('session');

  @override
  Future<void> resetPassword(String email) async {
    await _ensure();
    final ok = _db['_users']!.any((x) => (x['email'] as String).toLowerCase() == email.trim().toLowerCase());
    if (!ok) throw BackendException('Surel belum terdaftar.');
  }

  @override
  Future<void> updateProfile(AppUser user) async {
    final u = _db['_users']!.firstWhere((x) => x['id'] == user.id);
    u['nama'] = user.nama;
    u['telepon'] = user.telepon;
    await _save();
  }

  @override
  Future<Map<String, List<JsonMap>>> loadAll(AppUser? user) async {
    await _ensure();
    return {for (final t in kTables) t: (_db[t] ?? []).map((e) => Map<String, dynamic>.from(e)).toList()};
  }

  bool _match(JsonMap row, JsonMap m) => m.entries.every((e) => row[e.key] == e.value);

  @override
  Future<void> upsert(String table, JsonMap row) async {
    await _ensure();
    final list = _db.putIfAbsent(table, () => []);
    final keys = kKeys[table] ?? ['id'];
    final i = list.indexWhere((r) => keys.every((k) => r[k] == row[k]));
    final copy = jsonDecode(jsonEncode(row)) as JsonMap;
    if (i >= 0) {
      list[i] = {...list[i], ...copy};
    } else {
      list.add(copy);
    }
    await _save();
  }

  @override
  Future<void> remove(String table, JsonMap match) async {
    await _ensure();
    _db[table]?.removeWhere((r) => _match(r, match));
    await _save();
  }

  @override
  Future<void> changeStock(String productId, String ukuran, int jumlah) async {
    // Di mode demo, perubahan stok sudah disimpan lewat upsert produk.
  }

  @override
  Future<String> claimStore(String id, String nama, String lokasi, String userId) async {
    await _ensure();
    final stores = _db['stores']!;
    final mine = stores.where((s) => s['owner_id'] == userId).firstOrNull;
    if (mine != null) return mine['id'] as String;
    final free = stores.where((s) => s['owner_id'] == null && (s['nama'] as String).toLowerCase() == nama.trim().toLowerCase()).firstOrNull;
    if (free != null) {
      free['owner_id'] = userId;
      await _save();
      return free['id'] as String;
    }
    stores.add({'id': id, 'owner_id': userId, 'nama': nama.trim(), 'lokasi': lokasi, 'deskripsi': 'UMKM batik', 'avatar': '', 'jarak_km': 1.5});
    await _save();
    return id;
  }
}

// ---------------------------------------------------------------------------
// Supabase lewat REST (GoTrue untuk akun, PostgREST untuk data).
// ---------------------------------------------------------------------------
class SupabaseBackend implements Backend {
  SupabaseBackend({required this.url, required this.anonKey, KvStore? kv, http.Client? client})
      : _kv = kv ?? KvStore(),
        _http = client ?? http.Client();
  final String url;
  final String anonKey;
  final KvStore _kv;
  final http.Client _http;
  String? _access;
  String? _refresh;
  DateTime? _expires;

  @override
  bool get isRemote => true;
  @override
  String get label => 'Tersambung ke Supabase';

  Map<String, String> _headers({bool json = true, String? prefer}) => {
        'apikey': anonKey,
        'Authorization': 'Bearer ${_access ?? anonKey}',
        if (json) 'Content-Type': 'application/json',
        if (prefer != null) 'Prefer': prefer,
      };

  String _err(http.Response r) {
    try {
      final m = jsonDecode(r.body);
      if (m is Map) {
        final msg = (m['msg'] ?? m['message'] ?? m['error_description'] ?? m['error'] ?? '').toString();
        if (msg.contains('Invalid login')) return 'Surel atau kata sandi salah.';
        if (msg.contains('already registered')) return 'Surel ini sudah terdaftar. Silakan masuk.';
        if (msg.contains('Email not confirmed')) return 'Surel belum dikonfirmasi. Cek kotak masuk surelmu.';
        if (msg.contains('Password should be')) return 'Kata sandi minimal 8 karakter.';
        if (msg.isNotEmpty) return msg;
      }
    } catch (_) {}
    return 'Server sedang bermasalah (${r.statusCode}). Coba lagi.';
  }

  Future<http.Response> _send(Future<http.Response> Function() f) async {
    try {
      return await f().timeout(const Duration(seconds: 20));
    } catch (_) {
      throw BackendException('Tidak ada koneksi internet. Periksa jaringanmu.');
    }
  }

  Future<AppUser> _takeSession(JsonMap m) async {
    _access = m['access_token'] as String?;
    _refresh = m['refresh_token'] as String?;
    final exp = m['expires_in'];
    _expires = DateTime.now().add(Duration(seconds: exp is int ? exp : 3600));
    final u = m['user'] as Map;
    final meta = (u['user_metadata'] as Map?) ?? {};
    final user = AppUser(id: u['id'] as String, email: (u['email'] ?? '') as String, nama: (meta['nama'] ?? '') as String, telepon: (meta['telepon'] ?? '') as String);
    await _kv.write('supa_session', jsonEncode({'access': _access, 'refresh': _refresh, 'expires': _expires!.toIso8601String(), 'user': user.toMap()}));
    return user;
  }

  Future<void> _ensureFresh() async {
    if (_refresh == null || _expires == null) return;
    if (DateTime.now().isBefore(_expires!.subtract(const Duration(minutes: 2)))) return;
    final r = await _send(() => _http.post(Uri.parse('$url/auth/v1/token?grant_type=refresh_token'),
        headers: {'apikey': anonKey, 'Content-Type': 'application/json'}, body: jsonEncode({'refresh_token': _refresh})));
    if (r.statusCode == 200) {
      await _takeSession(jsonDecode(r.body) as JsonMap);
    } else {
      _access = _refresh = null;
      await _kv.delete('supa_session');
    }
  }

  @override
  Future<AppUser?> restore() async {
    final raw = await _kv.read('supa_session');
    if (raw == null) return null;
    try {
      final m = jsonDecode(raw) as JsonMap;
      _access = m['access'] as String?;
      _refresh = m['refresh'] as String?;
      _expires = DateTime.tryParse(m['expires'] as String? ?? '');
      final user = AppUser.fromMap(Map<String, dynamic>.from(m['user'] as Map));
      try {
        await _ensureFresh();
      } on BackendException {
        return user; // luring: tetap pakai sesi tersimpan
      }
      if (_access == null) return null;
      try {
        final p = await _get('profiles', 'id=eq.${user.id}&select=*');
        if (p.isNotEmpty) {
          user.nama = (p.first['nama'] ?? user.nama) as String;
          user.telepon = (p.first['telepon'] ?? user.telepon) as String;
        }
      } catch (_) {}
      return user;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AppUser> signIn(String email, String password) async {
    final r = await _send(() => _http.post(Uri.parse('$url/auth/v1/token?grant_type=password'),
        headers: {'apikey': anonKey, 'Content-Type': 'application/json'}, body: jsonEncode({'email': email.trim(), 'password': password})));
    if (r.statusCode != 200) throw BackendException(_err(r));
    final user = await _takeSession(jsonDecode(r.body) as JsonMap);
    try {
      final p = await _get('profiles', 'id=eq.${user.id}&select=*');
      if (p.isNotEmpty) {
        user.nama = (p.first['nama'] ?? '') as String;
        user.telepon = (p.first['telepon'] ?? '') as String;
      }
    } catch (_) {}
    return user;
  }

  @override
  Future<AppUser> signUp({required String nama, required String email, required String telepon, required String password}) async {
    final r = await _send(() => _http.post(Uri.parse('$url/auth/v1/signup'),
        headers: {'apikey': anonKey, 'Content-Type': 'application/json'},
        body: jsonEncode({'email': email.trim(), 'password': password, 'data': {'nama': nama.trim(), 'telepon': telepon.trim()}})));
    if (r.statusCode != 200) throw BackendException(_err(r));
    final m = jsonDecode(r.body) as JsonMap;
    if (m['access_token'] == null) {
      throw BackendException('Akun dibuat. Konfirmasi lewat tautan di surelmu, lalu masuk. (Matikan "Confirm email" di Supabase agar langsung bisa masuk.)');
    }
    return _takeSession(m);
  }

  @override
  Future<void> signOut() async {
    if (_access != null) {
      try {
        await _http.post(Uri.parse('$url/auth/v1/logout'), headers: _headers()).timeout(const Duration(seconds: 8));
      } catch (_) {}
    }
    _access = _refresh = null;
    await _kv.delete('supa_session');
  }

  @override
  Future<void> resetPassword(String email) async {
    final r = await _send(() => _http.post(Uri.parse('$url/auth/v1/recover'),
        headers: {'apikey': anonKey, 'Content-Type': 'application/json'}, body: jsonEncode({'email': email.trim()})));
    if (r.statusCode >= 300) throw BackendException(_err(r));
  }

  @override
  Future<void> updateProfile(AppUser user) => upsert('profiles', {'id': user.id, 'nama': user.nama, 'telepon': user.telepon, 'email': user.email});

  Future<List<JsonMap>> _get(String table, String query) async {
    await _ensureFresh();
    final r = await _send(() => _http.get(Uri.parse('$url/rest/v1/$table?$query'), headers: _headers(json: false)));
    if (r.statusCode != 200) throw BackendException(_err(r));
    return (jsonDecode(r.body) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  @override
  Future<Map<String, List<JsonMap>>> loadAll(AppUser? user) async {
    final result = <String, List<JsonMap>>{};
    await Future.wait(kTables.map((t) async {
      if (user == null && const {'favorites', 'addresses', 'orders', 'order_items', 'cash_sales', 'finance_entries', 'partnerships', 'messages', 'notifications'}.contains(t)) {
        result[t] = [];
        return;
      }
      result[t] = await _get(t, 'select=*&limit=2000');
    }));
    return result;
  }

  @override
  Future<void> upsert(String table, JsonMap row) async {
    await _ensureFresh();
    final keys = kKeys[table] ?? ['id'];
    final body = Map<String, dynamic>.from(row)..removeWhere((k, v) => k == 'waktu');
    final r = await _send(() => _http.post(Uri.parse('$url/rest/v1/$table?on_conflict=${keys.join(',')}'),
        headers: _headers(prefer: 'resolution=merge-duplicates,return=minimal'), body: jsonEncode(body)));
    if (r.statusCode >= 300) throw BackendException(_err(r));
  }

  @override
  Future<void> remove(String table, JsonMap match) async {
    await _ensureFresh();
    final q = match.entries.map((e) => '${e.key}=eq.${Uri.encodeQueryComponent('${e.value}')}').join('&');
    final r = await _send(() => _http.delete(Uri.parse('$url/rest/v1/$table?$q'), headers: _headers()));
    if (r.statusCode >= 300) throw BackendException(_err(r));
  }

  Future<dynamic> _rpc(String fn, JsonMap args) async {
    await _ensureFresh();
    final r = await _send(() => _http.post(Uri.parse('$url/rest/v1/rpc/$fn'), headers: _headers(), body: jsonEncode(args)));
    if (r.statusCode >= 300) throw BackendException(_err(r));
    return r.body.isEmpty ? null : jsonDecode(r.body);
  }

  @override
  Future<void> changeStock(String productId, String ukuran, int jumlah) =>
      _rpc('ubah_stok', {'p_product': productId, 'p_ukuran': ukuran, 'p_jumlah': jumlah});

  @override
  Future<String> claimStore(String id, String nama, String lokasi, String userId) async =>
      (await _rpc('klaim_toko', {'p_id': id, 'p_nama': nama, 'p_lokasi': lokasi})).toString();
}
