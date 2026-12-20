import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../util/format.dart';
import 'backend.dart';
import 'kv_store.dart';
import 'models.dart';

/// Langkah pelacakan paket setelah toko mengirim (detik sejak dikirim).
const trackingSteps = [
  (0, 'Paket diserahkan penjual ke kurir'),
  (20, 'Paket diterima di gudang kurir'),
  (40, 'Paket berangkat dari gudang'),
  (60, 'Paket dalam perjalanan antarkota'),
  (80, 'Paket transit di hub regional'),
  (100, 'Paket mendekati kota tujuan'),
  (120, 'Paket tiba di kota tujuan'),
];
const trackingTibaDetik = 120;

class Kurir {
  const Kurir(this.nama, this.ongkir, this.estimasi);
  final String nama;
  final int ongkir;
  final String estimasi;
}

const daftarKurir = [
  Kurir('JNE Reguler', 24000, 'Tiba 2 sampai 3 hari'),
  Kurir('J&T Express', 22000, 'Tiba 2 sampai 3 hari'),
  Kurir('SiCepat BEST', 30000, 'Tiba 1 sampai 2 hari'),
  Kurir('Kurir lokal Batik Kita', 15000, 'Tiba 1 sampai 2 hari'),
  Kurir('GoSend Instant', 45000, 'Tiba hari ini (dalam kota)'),
];
const kuponDiskon = 25000;

class ReportSummary {
  ReportSummary({required this.daring, required this.kasir, required this.catatMasuk, required this.pengeluaran, required this.modalTerjual, required this.nDaring, required this.nKasir});
  final int daring;
  final int kasir;
  final int catatMasuk;
  final int pengeluaran;
  final int modalTerjual;
  final int nDaring;
  final int nKasir;
  int get omzet => daring + kasir + catatMasuk;
  int get laba => omzet - modalTerjual - pengeluaran;
}

class AppState extends ChangeNotifier {
  AppState(this.backend, {KvStore? kv}) : _kv = kv ?? KvStore();
  final Backend backend;
  final KvStore _kv;

  bool ready = false;
  bool loading = false;
  String? loadError;
  AppUser? user;
  bool onboarded = false;
  ThemeMode themeMode = ThemeMode.dark;
  String mode = 'pembeli'; // pembeli | penjual

  List<Store> stores = [];
  List<Product> products = [];
  List<Review> reviews = [];
  Set<String> favorites = {};
  List<Address> addresses = [];
  List<Order> orders = [];
  List<OrderItem> orderItems = [];
  List<CashSale> cashSales = [];
  List<FinanceEntry> finance = [];
  List<Promo> promos = [];
  List<Partnership> partnerships = [];
  List<ForumTopic> topics = [];
  List<ForumReply> replies = [];
  List<Message> messages = [];
  List<AppNotification> notifications = [];
  List<CartItem> cart = [];
  Set<String> followedStores = {};
  Set<String> trainingsJoined = {};
  List<CashLine> kasir = [];
  Timer? _ticker;

  // ---------------------------------------------------------------- startup
  Future<void> init() async {
    // P01 tampil tiap aplikasi/tab baru dibuka; saat refresh (sesi sama) langsung ke halaman terakhir.
    onboarded = SessionFlag.get('masuk');
    try {
      final raw = await _kv.read('prefs');
      if (raw != null) {
        final p = jsonDecode(raw) as Map<String, dynamic>;
        themeMode = ThemeMode.values.firstWhere((m) => m.name == p['theme'], orElse: () => ThemeMode.dark);
        mode = (p['mode'] as String?) ?? 'pembeli';
        cart = ((p['cart'] as List?) ?? []).map((e) => CartItem.fromMap(Map<String, dynamic>.from(e as Map))).toList();
        followedStores = Set<String>.from((p['follow'] as List?) ?? []);
        trainingsJoined = Set<String>.from((p['training'] as List?) ?? []);
      }
    } catch (_) {}
    try {
      user = await backend.restore();
    } catch (_) {
      user = null;
    }
    await refresh(silent: true);
    if (myStore == null && mode == 'penjual') mode = 'pembeli';
    ready = true;
    _ticker = Timer.periodic(const Duration(seconds: 5), (_) {
      if (orders.any((o) => o.status == OrderStatus.dikirim)) notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _savePrefs() => _kv.write(
      'prefs',
      jsonEncode({
        'onboarded': onboarded,
        'theme': themeMode.name,
        'mode': mode,
        'cart': cart.map((e) => e.toMap()).toList(),
        'follow': followedStores.toList(),
        'training': trainingsJoined.toList(),
      }));

  Future<void> refresh({bool silent = false}) async {
    loading = true;
    if (!silent) notifyListeners();
    try {
      final d = await backend.loadAll(user);
      List<T> map<T>(String t, T Function(JsonMap) f) => (d[t] ?? []).map(f).toList();
      stores = map('stores', Store.fromMap);
      products = map('products', Product.fromMap);
      reviews = map('reviews', Review.fromMap);
      favorites = (d['favorites'] ?? []).where((r) => r['user_id'] == user?.id).map((r) => r['product_id'] as String).toSet();
      addresses = map('addresses', Address.fromMap).where((a) => a.userId == user?.id).toList();
      orders = map('orders', Order.fromMap)..sort((a, b) => b.dibuat.compareTo(a.dibuat));
      orderItems = map('order_items', OrderItem.fromMap);
      cashSales = map('cash_sales', CashSale.fromMap)..sort((a, b) => b.dibuat.compareTo(a.dibuat));
      finance = map('finance_entries', FinanceEntry.fromMap)..sort((a, b) => b.dibuat.compareTo(a.dibuat));
      promos = map('promos', Promo.fromMap);
      partnerships = map('partnerships', Partnership.fromMap);
      topics = map('forum_topics', ForumTopic.fromMap)..sort((a, b) => b.dibuat.compareTo(a.dibuat));
      replies = map('forum_replies', ForumReply.fromMap)..sort((a, b) => a.dibuat.compareTo(b.dibuat));
      messages = map('messages', Message.fromMap)..sort((a, b) => a.dibuat.compareTo(b.dibuat));
      notifications = map('notifications', AppNotification.fromMap).where((n) => n.userId == user?.id).toList()..sort((a, b) => b.dibuat.compareTo(a.dibuat));
      cart.removeWhere((c) => productById(c.productId) == null);
      loadError = null;
    } catch (e) {
      loadError = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  // ---------------------------------------------------------------- prefs
  void setTheme(ThemeMode m) {
    themeMode = m;
    _savePrefs();
    notifyListeners();
  }

  void finishOnboarding() {
    onboarded = true;
    SessionFlag.set('masuk', true);
    _savePrefs();
    notifyListeners();
  }

  void setMode(String m) {
    mode = m;
    _savePrefs();
    notifyListeners();
  }

  // ---------------------------------------------------------------- lookup
  Product? productById(String? id) => products.where((p) => p.id == id).firstOrNull;
  Store? storeById(String? id) => stores.where((s) => s.id == id).firstOrNull;
  Store? get myStore => user == null ? null : stores.where((s) => s.ownerId == user!.id).firstOrNull;
  bool get isSeller => myStore != null;
  List<Product> get catalog => products.where((p) => p.aktif).toList();
  List<Product> productsOf(String storeId) => products.where((p) => p.storeId == storeId && p.aktif).toList();
  List<Review> reviewsOf(String productId) {
    final r = reviews.where((x) => x.productId == productId).toList();
    r.sort((a, b) => b.dibuat.compareTo(a.dibuat));
    return r;
  }

  List<OrderItem> itemsOf(String orderId) => orderItems.where((i) => i.orderId == orderId).toList();
  List<Order> get myOrders => user == null ? [] : orders.where((o) => o.buyerId == user!.id).toList();
  List<Order> get storeOrders => myStore == null ? [] : orders.where((o) => o.storeId == myStore!.id).toList();

  double ratingOf(Product p) {
    final extra = reviews.where((r) => r.productId == p.id && r.waktuTeks == null).toList();
    if (extra.isEmpty) return p.rating;
    final sum = p.rating * p.jumlahUlasan + extra.fold<int>(0, (a, r) => a + r.bintang);
    return sum / (p.jumlahUlasan + extra.length);
  }

  int ulasanOf(Product p) => p.jumlahUlasan + reviews.where((r) => r.productId == p.id && r.waktuTeks == null).length;

  Promo? promoOf(Product p) =>
      promos.where((x) => x.berlaku() && x.storeId == p.storeId && (x.productId == null || x.productId == p.id) && x.jenis != 'ongkir').firstOrNull;
  int hargaOf(Product p) => promoOf(p)?.hargaSetelah(p.harga) ?? p.harga;
  bool gratisOngkirToko(String storeId) => promos.any((x) => x.berlaku() && x.storeId == storeId && x.jenis == 'ongkir');

  /// Stok yang masih bisa dimasukkan keranjang (stok toko dikurangi isi keranjang).
  int sisaStok(Product p, [String ukuran = '']) {
    final inCart = cart.where((c) => c.productId == p.id && (ukuran.isEmpty || c.ukuran == ukuran)).fold<int>(0, (a, c) => a + c.jumlah);
    final base = ukuran.isEmpty ? p.stok : p.stokUkuranOf(ukuran);
    return base - inCart;
  }

  List<Product> search(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return [];
    return catalog.where((p) {
      final st = storeById(p.storeId)?.nama.toLowerCase() ?? '';
      return p.nama.toLowerCase().contains(s) || p.meta.toLowerCase().contains(s) || p.deskripsi.toLowerCase().contains(s) || st.contains(s) || p.kategori.contains(s);
    }).toList();
  }

  // ---------------------------------------------------------------- akun
  Future<void> signIn(String email, String pass) async {
    user = await backend.signIn(email, pass);
    onboarded = true;
    SessionFlag.set('masuk', true);
    await refresh(silent: true);
    await _pushToast('Berhasil masuk');
  }

  Future<void> signUp({required String nama, required String email, required String telepon, required String pass, String? namaToko, String? lokasiToko}) async {
    user = await backend.signUp(nama: nama, email: email, telepon: telepon, password: pass);
    onboarded = true;
    SessionFlag.set('masuk', true);
    try {
      await backend.updateProfile(user!);
    } catch (_) {}
    await _notify(user!.id, 'Selamat datang di Batik Kita', 'Temukan kain dan pakaian batik langsung dari pengrajin. Baca juga artikel motif di menu Belajar.');
    if (namaToko != null && namaToko.trim().isNotEmpty) {
      await openStore(namaToko, lokasiToko ?? '');
    }
    await refresh(silent: true);
  }

  Future<void> openStore(String nama, String lokasi) async {
    final id = await backend.claimStore(newId('toko'), nama.trim(), lokasi.trim(), user!.id);
    await refresh(silent: true);
    final s = storeById(id);
    if (s != null && lokasi.trim().isNotEmpty && s.lokasi.isEmpty) {
      s.lokasi = lokasi.trim();
      await backend.upsert('stores', s.toMap());
    }
    mode = 'penjual';
    onboarded = true;
    SessionFlag.set('masuk', true);
    await _savePrefs();
    notifyListeners();
  }

  Future<void> signOut() async {
    await backend.signOut();
    user = null;
    mode = 'pembeli';
    onboarded = false;
    SessionFlag.set('masuk', false);
    kasir.clear();
    await _savePrefs();
    await refresh(silent: true);
  }

  Future<void> updateProfile(String nama, String telepon) async {
    user!
      ..nama = nama.trim()
      ..telepon = telepon.trim();
    await backend.updateProfile(user!);
    notifyListeners();
  }

  Future<void> _pushToast(String _) async {}

  // ---------------------------------------------------------------- favorit & alamat
  Future<bool> toggleFavorite(String productId) async {
    final row = {'user_id': user!.id, 'product_id': productId};
    if (favorites.remove(productId)) {
      notifyListeners();
      await backend.remove('favorites', row);
      return false;
    }
    favorites.add(productId);
    notifyListeners();
    await backend.upsert('favorites', row);
    return true;
  }

  Address? get mainAddress => addresses.where((a) => a.utama).firstOrNull ?? addresses.firstOrNull;

  Future<void> saveAddress(Address a) async {
    if (addresses.isEmpty) a.utama = true;
    final i = addresses.indexWhere((x) => x.id == a.id);
    if (i >= 0) {
      addresses[i] = a;
    } else {
      addresses.add(a);
    }
    if (a.utama) await setMainAddress(a.id, save: false);
    await backend.upsert('addresses', a.toMap());
    notifyListeners();
  }

  Future<void> setMainAddress(String id, {bool save = true}) async {
    for (final a in addresses) {
      final was = a.utama;
      a.utama = a.id == id;
      if (save && was != a.utama) await backend.upsert('addresses', a.toMap());
    }
    notifyListeners();
  }

  Future<void> deleteAddress(String id) async {
    addresses.removeWhere((a) => a.id == id);
    await backend.remove('addresses', {'id': id});
    if (addresses.isNotEmpty && !addresses.any((a) => a.utama)) await setMainAddress(addresses.first.id);
    notifyListeners();
  }

  // ---------------------------------------------------------------- keranjang
  int get cartCount => cart.fold(0, (a, c) => a + c.jumlah);
  int cartSubtotal([Iterable<CartItem>? items]) => (items ?? cart).fold(0, (a, c) {
        final p = productById(c.productId);
        return p == null ? a : a + hargaOf(p) * c.jumlah;
      });

  /// Mengembalikan pesan galat, atau null bila berhasil.
  String? addToCart(Product p, {String ukuran = '', int jumlah = 1}) {
    if (p.pakaiUkuran && ukuran.isEmpty) return 'Pilih ukuran dulu';
    if (sisaStok(p) < jumlah || (ukuran.isNotEmpty && sisaStok(p, ukuran) < jumlah)) return 'Stok habis';
    final c = cart.where((x) => x.productId == p.id && x.ukuran == ukuran).firstOrNull;
    if (c != null) {
      c.jumlah += jumlah;
    } else {
      cart.add(CartItem(productId: p.id, ukuran: ukuran, jumlah: jumlah));
    }
    _savePrefs();
    notifyListeners();
    return null;
  }

  String? changeCartQty(CartItem c, int delta) {
    final p = productById(c.productId);
    if (p == null) return null;
    if (delta > 0 && (sisaStok(p) < delta || (c.ukuran.isNotEmpty && sisaStok(p, c.ukuran) < delta))) return 'Stok maksimal';
    c.jumlah += delta;
    if (c.jumlah <= 0) cart.remove(c);
    _savePrefs();
    notifyListeners();
    return null;
  }

  void removeFromCart(CartItem c) {
    cart.remove(c);
    _savePrefs();
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    _savePrefs();
    notifyListeners();
  }

  // ---------------------------------------------------------------- pesanan
  /// Membuat pesanan (satu per toko) berstatus menunggu bayar. Mengembalikan id pesanan.
  Future<List<String>> checkout({required List<CartItem> items, required Address alamat, required Kurir kurir, required bool pakaiDiskon, required bool gratisOngkir}) async {
    final byStore = <String, List<CartItem>>{};
    for (final c in items) {
      final p = productById(c.productId);
      if (p == null) continue;
      byStore.putIfAbsent(p.storeId, () => []).add(c);
    }
    final ids = <String>[];
    var diskonSisa = pakaiDiskon ? kuponDiskon : 0;
    for (final e in byStore.entries) {
      final sub = cartSubtotal(e.value);
      final ongkir = (gratisOngkir || gratisOngkirToko(e.key)) ? 0 : kurir.ongkir;
      final disk = diskonSisa > sub ? sub : diskonSisa;
      diskonSisa -= disk;
      final o = Order(
        id: newId('psn'),
        kode: kodePesanan(),
        buyerId: user!.id,
        buyerNama: user!.nama,
        storeId: e.key,
        alamat: {'label': alamat.label, 'penerima': alamat.penerima, 'telepon': alamat.telepon, 'alamat': alamat.alamat, 'kota': alamat.kota},
        kurir: kurir.nama,
        ongkir: ongkir,
        subtotal: sub,
        diskon: disk,
        total: sub + ongkir - disk,
      );
      orders.insert(0, o);
      await backend.upsert('orders', o.toMap());
      for (final c in e.value) {
        final p = productById(c.productId)!;
        final it = OrderItem(id: newId('itm'), orderId: o.id, productId: p.id, nama: p.nama, harga: hargaOf(p), modal: p.modal, jumlah: c.jumlah, ukuran: c.ukuran, gambar: p.gambarUtama);
        orderItems.add(it);
        await backend.upsert('order_items', it.toMap());
      }
      ids.add(o.id);
    }
    cart.removeWhere((c) => items.contains(c));
    await _savePrefs();
    notifyListeners();
    return ids;
  }

  Future<void> _adjustStock(String productId, String ukuran, int jumlah) async {
    final p = productById(productId);
    if (p == null) return;
    p.stok = (p.stok - jumlah).clamp(0, 1 << 30);
    p.terjual = (p.terjual + jumlah).clamp(0, 1 << 30);
    if (ukuran.isNotEmpty && p.stokUkuran.containsKey(ukuran)) {
      p.stokUkuran[ukuran] = (p.stokUkuran[ukuran]! - jumlah).clamp(0, 1 << 30);
    }
    if (backend.isRemote) {
      await backend.changeStock(productId, ukuran, jumlah);
    } else {
      await backend.upsert('products', p.toMap());
    }
  }

  Future<void> payOrders(List<String> ids, String metode) async {
    for (final id in ids) {
      final o = orders.firstWhere((x) => x.id == id);
      if (o.status != OrderStatus.menungguBayar) continue;
      o
        ..status = OrderStatus.dikemas
        ..metode = metode;
      await backend.upsert('orders', o.toMap());
      for (final it in itemsOf(o.id)) {
        await _adjustStock(it.productId ?? '', it.ukuran, it.jumlah);
      }
      await _notify(o.buyerId, 'Pembayaran berhasil', 'Pesanan #${o.kode} sedang menunggu dikemas penjual.', 'pesanan:${o.id}');
      final owner = storeById(o.storeId)?.ownerId;
      if (owner != null) await _notify(owner, 'Pesanan baru #${o.kode}', '${o.buyerNama.isEmpty ? 'Pembeli' : o.buyerNama} membayar ${rupiah(o.total)}. Segera kemas pesanan.', 'toko:${o.id}');
    }
    notifyListeners();
  }

  Future<void> cancelOrder(Order o) async {
    o.status = OrderStatus.batal;
    await backend.upsert('orders', o.toMap());
    notifyListeners();
  }

  Future<void> shipOrder(Order o, String resi) async {
    o
      ..status = OrderStatus.dikirim
      ..resi = resi
      ..dikirimPada = DateTime.now();
    await backend.upsert('orders', o.toMap());
    await _notify(o.buyerId, 'Pesanan sedang dikirim', '#${o.kode} sudah diserahkan ke kurir. Ketuk untuk melacak.', 'pesanan:${o.id}');
    notifyListeners();
  }

  /// Detik sejak dikirim, untuk simulasi pelacakan.
  int trackingSeconds(Order o) => o.dikirimPada == null ? -1 : DateTime.now().difference(o.dikirimPada!).inSeconds;
  bool paketTiba(Order o) => o.status == OrderStatus.selesai || (o.status == OrderStatus.dikirim && trackingSeconds(o) >= trackingTibaDetik);

  Future<void> completeOrder(Order o) async {
    o
      ..status = OrderStatus.selesai
      ..selesaiPada = DateTime.now();
    await backend.upsert('orders', o.toMap());
    await _notify(o.buyerId, 'Pesanan selesai', 'Terima kasih! Pesanan #${o.kode} sudah kamu terima.', 'pesanan:${o.id}');
    final owner = storeById(o.storeId)?.ownerId;
    if (owner != null) await _notify(owner, 'Pesanan #${o.kode} selesai', 'Omzet ${rupiah(o.subtotal)} tercatat di laporan.', 'toko:${o.id}');
    notifyListeners();
  }

  Future<void> submitReviews(Order o, int bintang, String teks, List<String> tags) async {
    final isi = [if (tags.isNotEmpty) tags.join(', '), if (teks.trim().isNotEmpty) teks.trim()].join('. ');
    for (final it in itemsOf(o.id).where((i) => !i.diulas)) {
      final r = Review(
        id: newId('ul'),
        productId: it.productId ?? '',
        userId: user!.id,
        nama: user!.nama.isEmpty ? 'Pembeli' : user!.nama,
        bintang: bintang,
        teks: isi,
        varian: it.ukuran.isNotEmpty ? 'Ukuran ${it.ukuran}' : (productById(it.productId)?.meta.split('·').last.trim() ?? ''),
      );
      reviews.add(r);
      await backend.upsert('reviews', r.toMap());
      it.diulas = true;
      await backend.upsert('order_items', it.toMap());
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------- notifikasi & pesan
  Future<void> _notify(String userId, String judul, String isi, [String tujuan = '']) async {
    final n = AppNotification(id: newId('ntf'), userId: userId, judul: judul, isi: isi, tujuan: tujuan);
    if (userId == user?.id) notifications.insert(0, n);
    try {
      await backend.upsert('notifications', n.toMap());
    } catch (_) {}
  }

  int get unreadCount => notifications.where((n) => !n.dibaca).length;
  Future<void> markAllRead() async {
    for (final n in notifications.where((n) => !n.dibaca)) {
      n.dibaca = true;
      try {
        await backend.upsert('notifications', n.toMap());
      } catch (_) {}
    }
    notifyListeners();
  }

  List<Message> chatOf(String storeId, String buyerId) => messages.where((m) => m.storeId == storeId && m.buyerId == buyerId).toList();

  Future<void> sendMessage(String storeId, String buyerId, String dari, String isi) async {
    final m = Message(id: newId('msg'), storeId: storeId, buyerId: buyerId, dari: dari, isi: isi.trim());
    messages.add(m);
    notifyListeners();
    await backend.upsert('messages', m.toMap());
    if (dari == 'pembeli') {
      final owner = storeById(storeId)?.ownerId;
      if (owner != null) await _notify(owner, 'Pesan baru dari pembeli', isi.trim(), 'chat:$storeId:$buyerId');
    } else {
      await _notify(buyerId, 'Balasan dari ${storeById(storeId)?.nama ?? 'penjual'}', isi.trim(), 'chat:$storeId:$buyerId');
    }
  }

  // ---------------------------------------------------------------- toko & produk
  void toggleFollow(String storeId) {
    if (!followedStores.remove(storeId)) followedStores.add(storeId);
    _savePrefs();
    notifyListeners();
  }

  void joinTraining(String id) {
    trainingsJoined.add(id);
    _savePrefs();
    notifyListeners();
  }

  Future<void> saveStore(Store s) async {
    await backend.upsert('stores', s.toMap());
    notifyListeners();
  }

  Future<void> saveProduct(Product p) async {
    if (p.pakaiUkuran) p.stok = p.stokUkuran.values.fold(0, (a, b) => a + b);
    final i = products.indexWhere((x) => x.id == p.id);
    if (i >= 0) {
      products[i] = p;
    } else {
      products.add(p);
    }
    await backend.upsert('products', p.toMap());
    notifyListeners();
  }

  Future<void> deleteProduct(Product p) async {
    p.aktif = false;
    await backend.upsert('products', p.toMap());
    notifyListeners();
  }

  // ---------------------------------------------------------------- kasir
  int get kasirTotal => kasir.fold(0, (a, l) => a + l.harga * l.jumlah);
  int get kasirCount => kasir.fold(0, (a, l) => a + l.jumlah);
  int kasirQty(String productId) => kasir.where((l) => l.productId == productId).fold(0, (a, l) => a + l.jumlah);

  String? kasirAdd(Product p, {String ukuran = ''}) {
    if (p.pakaiUkuran && ukuran.isEmpty) return 'Pilih ukuran dulu';
    final used = kasir.where((l) => l.productId == p.id && (ukuran.isEmpty || l.ukuran == ukuran)).fold<int>(0, (a, l) => a + l.jumlah);
    final avail = ukuran.isEmpty ? p.stok : p.stokUkuranOf(ukuran);
    if (used >= avail) return 'Stok habis';
    final l = kasir.where((x) => x.productId == p.id && x.ukuran == ukuran).firstOrNull;
    if (l != null) {
      l.jumlah++;
    } else {
      kasir.add(CashLine(productId: p.id, nama: p.nama, harga: hargaOf(p), modal: p.modal, ukuran: ukuran));
    }
    notifyListeners();
    return null;
  }

  void kasirChange(CashLine l, int delta) {
    if (delta > 0) {
      final p = productById(l.productId);
      if (p != null) {
        final err = kasirAdd(p, ukuran: l.ukuran);
        if (err != null) return;
        return;
      }
    }
    l.jumlah += delta;
    if (l.jumlah <= 0) kasir.remove(l);
    notifyListeners();
  }

  void kasirClear() {
    kasir.clear();
    notifyListeners();
  }

  Future<CashSale> kasirPay(String metode, int diterima) async {
    final s = CashSale(
      id: newId('ksr'),
      storeId: myStore!.id,
      kode: kodeTrx(),
      metode: metode,
      total: kasirTotal,
      diterima: metode == 'Tunai' ? diterima : kasirTotal,
      modal: kasir.fold(0, (a, l) => a + l.modal * l.jumlah),
      items: kasir.map((l) => CashLine.fromMap(l.toMap())).toList(),
    );
    cashSales.insert(0, s);
    await backend.upsert('cash_sales', s.toMap());
    for (final l in s.items) {
      await _adjustStock(l.productId, l.ukuran, l.jumlah);
    }
    kasir.clear();
    notifyListeners();
    return s;
  }

  // ---------------------------------------------------------------- keuangan
  Future<void> addFinance(String jenis, int nominal, String ket, DateTime tanggal) async {
    final f = FinanceEntry(id: newId('keu'), storeId: myStore!.id, jenis: jenis, nominal: nominal, keterangan: ket.trim(), tanggal: tanggal);
    finance.insert(0, f);
    await backend.upsert('finance_entries', f.toMap());
    notifyListeners();
  }

  ReportSummary report(DateTime from, DateTime to) {
    final sid = myStore?.id;
    bool inRange(DateTime d) => !d.isBefore(from) && d.isBefore(to);
    final done = orders.where((o) => o.storeId == sid && o.status == OrderStatus.selesai && inRange(o.selesaiPada ?? o.dibuat)).toList();
    final cs = cashSales.where((c) => c.storeId == sid && inRange(c.dibuat)).toList();
    final fe = finance.where((f) => f.storeId == sid && inRange(f.tanggal)).toList();
    var modal = cs.fold<int>(0, (a, c) => a + c.modal);
    for (final o in done) {
      modal += itemsOf(o.id).fold<int>(0, (a, i) => a + i.modal * i.jumlah);
    }
    return ReportSummary(
      daring: done.fold(0, (a, o) => a + o.subtotal),
      kasir: cs.fold(0, (a, c) => a + c.total),
      catatMasuk: fe.where((f) => f.jenis == 'pemasukan').fold(0, (a, f) => a + f.nominal),
      pengeluaran: fe.where((f) => f.jenis == 'pengeluaran').fold(0, (a, f) => a + f.nominal),
      modalTerjual: modal,
      nDaring: done.length,
      nKasir: cs.length,
    );
  }

  /// Catatan gabungan untuk laporan: (waktu, judul, keterangan, nominal bertanda).
  List<(DateTime, String, String, int)> ledger() {
    final sid = myStore?.id;
    final l = <(DateTime, String, String, int)>[
      for (final o in orders.where((o) => o.storeId == sid && o.status == OrderStatus.selesai)) (o.selesaiPada ?? o.dibuat, 'Pesanan daring #${o.kode}', 'Pemasukan', o.subtotal),
      for (final c in cashSales.where((c) => c.storeId == sid)) (c.dibuat, 'Kasir #${c.kode}', 'Pemasukan · ${c.metode}', c.total),
      for (final f in finance.where((f) => f.storeId == sid))
        (f.dibuat, f.keterangan.isEmpty ? (f.jenis == 'modal' ? 'Tambahan modal' : f.jenis) : f.keterangan, f.jenis == 'pengeluaran' ? 'Pengeluaran' : (f.jenis == 'modal' ? 'Modal' : 'Pemasukan'), f.jenis == 'pengeluaran' ? -f.nominal : f.nominal),
    ];
    l.sort((a, b) => b.$1.compareTo(a.$1));
    return l;
  }

  // ---------------------------------------------------------------- promo & mitra
  Future<void> savePromo(Promo p) async {
    promos.add(p);
    await backend.upsert('promos', p.toMap());
    notifyListeners();
  }

  Future<void> publishPromo(Promo p) async {
    p.status = 'aktif';
    await backend.upsert('promos', p.toMap());
    notifyListeners();
  }

  Future<void> endPromo(Promo p) async {
    p.status = 'selesai';
    await backend.upsert('promos', p.toMap());
    notifyListeners();
  }

  List<Promo> get myPromos => promos.where((p) => p.storeId == myStore?.id).toList()..sort((a, b) => b.dibuat.compareTo(a.dibuat));

  Future<void> invitePartner(String mitra, String jenis) async {
    final p = Partnership(id: newId('mtr'), storeId: myStore!.id, mitra: mitra, jenis: jenis);
    partnerships.add(p);
    await backend.upsert('partnerships', p.toMap());
    notifyListeners();
  }

  Future<void> activatePartner(Partnership p) async {
    p.status = 'aktif';
    await backend.upsert('partnerships', p.toMap());
    notifyListeners();
  }

  // ---------------------------------------------------------------- forum
  Future<ForumTopic> addTopic(String kategori, String judul, String isi) async {
    final t = ForumTopic(id: newId('frm'), userId: user!.id, nama: user!.nama.isEmpty ? 'Pengguna' : user!.nama, peran: isSeller ? 'Penjual, ${myStore!.nama}' : 'Pembeli', kategori: kategori, judul: judul.trim(), isi: isi.trim());
    topics.insert(0, t);
    await backend.upsert('forum_topics', t.toMap());
    notifyListeners();
    return t;
  }

  Future<void> addReply(String topicId, String isi) async {
    final r = ForumReply(id: newId('blz'), topicId: topicId, userId: user!.id, nama: user!.nama.isEmpty ? 'Pengguna' : user!.nama, isi: isi.trim());
    replies.add(r);
    notifyListeners();
    await backend.upsert('forum_replies', r.toMap());
  }
}
