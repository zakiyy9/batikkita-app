// Model data BatikKita. Nama kolom mengikuti tabel Supabase (supabase/schema.sql).

typedef JsonMap = Map<String, dynamic>;

DateTime _dt(dynamic v) => v == null ? DateTime.now() : (DateTime.tryParse(v.toString())?.toLocal() ?? DateTime.now());
DateTime? _dtn(dynamic v) => v == null ? null : DateTime.tryParse(v.toString())?.toLocal();
int _i(dynamic v) => v is int ? v : (v is num ? v.round() : int.tryParse('${v ?? 0}') ?? 0);
double _d(dynamic v) => v is num ? v.toDouble() : double.tryParse('${v ?? 0}') ?? 0;
String _s(dynamic v) => v?.toString() ?? '';
String _iso(DateTime d) => d.toUtc().toIso8601String();

const ukuranUrut = ['S', 'M', 'L', 'XL'];

class AppUser {
  AppUser({required this.id, required this.email, this.nama = '', this.telepon = ''});
  final String id;
  final String email;
  String nama;
  String telepon;
  JsonMap toMap() => {'id': id, 'email': email, 'nama': nama, 'telepon': telepon};
  factory AppUser.fromMap(JsonMap m) => AppUser(id: _s(m['id']), email: _s(m['email']), nama: _s(m['nama']), telepon: _s(m['telepon']));
}

class Store {
  Store({required this.id, this.ownerId, required this.nama, this.lokasi = '', this.deskripsi = '', this.avatar = '', this.jarakKm = 0});
  final String id;
  String? ownerId;
  String nama;
  String lokasi;
  String deskripsi;
  String avatar;
  double jarakKm;
  factory Store.fromMap(JsonMap m) => Store(
        id: _s(m['id']),
        ownerId: m['owner_id']?.toString(),
        nama: _s(m['nama']),
        lokasi: _s(m['lokasi']),
        deskripsi: _s(m['deskripsi']),
        avatar: _s(m['avatar']),
        jarakKm: _d(m['jarak_km']),
      );
  JsonMap toMap() => {'id': id, 'owner_id': ownerId, 'nama': nama, 'lokasi': lokasi, 'deskripsi': deskripsi, 'avatar': avatar, 'jarak_km': jarakKm};
}

class Product {
  Product({
    required this.id,
    required this.storeId,
    required this.nama,
    required this.kategori,
    required this.harga,
    this.modal = 0,
    this.meta = '',
    this.deskripsi = '',
    this.stok = 0,
    Map<String, int>? stokUkuran,
    List<String>? gambar,
    this.rating = 0,
    this.jumlahUlasan = 0,
    this.terjual = 0,
    this.favoritToko = false,
    this.aktif = true,
    DateTime? dibuat,
  })  : stokUkuran = stokUkuran ?? {},
        gambar = gambar ?? [],
        dibuat = dibuat ?? DateTime.now();

  final String id;
  final String storeId;
  String nama;
  String kategori; // kain | pakaian | aksesori
  int harga;
  int modal;
  String meta;
  String deskripsi;
  int stok;
  Map<String, int> stokUkuran;
  List<String> gambar;
  double rating;
  int jumlahUlasan;
  int terjual;
  bool favoritToko;
  bool aktif;
  DateTime dibuat;

  /// Produk berukuran (baju) wajib memilih ukuran sebelum dibeli.
  bool get pakaiUkuran => stokUkuran.isNotEmpty;
  String get gambarUtama => gambar.isEmpty ? '' : gambar.first;
  String get kategoriLabel => switch (kategori) { 'pakaian' => 'Pakaian', 'aksesori' => 'Aksesori', _ => 'Kain' };
  int stokUkuranOf(String u) => stokUkuran[u] ?? 0;

  factory Product.fromMap(JsonMap m) {
    final su = <String, int>{};
    final raw = m['stok_ukuran'];
    if (raw is Map) {
      for (final u in ukuranUrut) {
        if (raw.containsKey(u)) su[u] = _i(raw[u]);
      }
    }
    final g = m['gambar'];
    return Product(
      id: _s(m['id']),
      storeId: _s(m['store_id']),
      nama: _s(m['nama']),
      kategori: _s(m['kategori']).isEmpty ? 'kain' : _s(m['kategori']),
      harga: _i(m['harga']),
      modal: _i(m['modal']),
      meta: _s(m['meta']),
      deskripsi: _s(m['deskripsi']),
      stok: _i(m['stok']),
      stokUkuran: su,
      gambar: g is List ? g.map((e) => e.toString()).toList() : [],
      rating: _d(m['rating']),
      jumlahUlasan: _i(m['jumlah_ulasan']),
      terjual: _i(m['terjual']),
      favoritToko: m['favorit_toko'] == true,
      aktif: m['aktif'] != false,
      dibuat: _dt(m['dibuat']),
    );
  }
  JsonMap toMap() => {
        'id': id,
        'store_id': storeId,
        'nama': nama,
        'kategori': kategori,
        'harga': harga,
        'modal': modal,
        'meta': meta,
        'deskripsi': deskripsi,
        'stok': stok,
        'stok_ukuran': stokUkuran,
        'gambar': gambar,
        'rating': rating,
        'jumlah_ulasan': jumlahUlasan,
        'terjual': terjual,
        'favorit_toko': favoritToko,
        'aktif': aktif,
        'dibuat': _iso(dibuat),
      };
}

class Review {
  Review({required this.id, required this.productId, this.userId, required this.nama, required this.bintang, this.teks = '', this.varian = '', DateTime? dibuat, this.waktuTeks})
      : dibuat = dibuat ?? DateTime.now();
  final String id;
  final String productId;
  final String? userId;
  final String nama;
  final int bintang;
  final String teks;
  final String varian;
  final DateTime dibuat;
  final String? waktuTeks; // khusus data contoh
  factory Review.fromMap(JsonMap m) => Review(
        id: _s(m['id']),
        productId: _s(m['product_id']),
        userId: m['user_id']?.toString(),
        nama: _s(m['nama']),
        bintang: _i(m['bintang']).clamp(1, 5),
        teks: _s(m['teks']),
        varian: _s(m['varian']),
        dibuat: _dt(m['dibuat']),
        waktuTeks: m['waktu']?.toString(),
      );
  JsonMap toMap() => {'id': id, 'product_id': productId, 'user_id': userId, 'nama': nama, 'bintang': bintang, 'teks': teks, 'varian': varian, 'dibuat': _iso(dibuat)};
}

class Address {
  Address({required this.id, required this.userId, this.label = 'Rumah', required this.penerima, required this.telepon, required this.alamat, required this.kota, this.utama = false});
  final String id;
  final String userId;
  String label;
  String penerima;
  String telepon;
  String alamat;
  String kota;
  bool utama;
  String get ringkas => '$alamat, $kota';
  factory Address.fromMap(JsonMap m) => Address(
        id: _s(m['id']),
        userId: _s(m['user_id']),
        label: _s(m['label']),
        penerima: _s(m['penerima']),
        telepon: _s(m['telepon']),
        alamat: _s(m['alamat']),
        kota: _s(m['kota']),
        utama: m['utama'] == true,
      );
  JsonMap toMap() => {'id': id, 'user_id': userId, 'label': label, 'penerima': penerima, 'telepon': telepon, 'alamat': alamat, 'kota': kota, 'utama': utama};
}

class OrderStatus {
  static const menungguBayar = 'menunggu_bayar';
  static const dikemas = 'dikemas';
  static const dikirim = 'dikirim';
  static const selesai = 'selesai';
  static const batal = 'batal';
}

class Order {
  Order({
    required this.id,
    required this.kode,
    required this.buyerId,
    this.buyerNama = '',
    required this.storeId,
    this.status = OrderStatus.menungguBayar,
    JsonMap? alamat,
    this.kurir = '',
    this.ongkir = 0,
    this.subtotal = 0,
    this.diskon = 0,
    this.total = 0,
    this.metode = '',
    this.resi = '',
    this.dikirimPada,
    this.selesaiPada,
    DateTime? dibuat,
  })  : alamat = alamat ?? {},
        dibuat = dibuat ?? DateTime.now();
  final String id;
  final String kode;
  final String buyerId;
  String buyerNama;
  final String storeId;
  String status;
  JsonMap alamat;
  String kurir;
  int ongkir;
  int subtotal;
  int diskon;
  int total;
  String metode;
  String resi;
  DateTime? dikirimPada;
  DateTime? selesaiPada;
  final DateTime dibuat;

  factory Order.fromMap(JsonMap m) => Order(
        id: _s(m['id']),
        kode: _s(m['kode']),
        buyerId: _s(m['buyer_id']),
        buyerNama: _s(m['buyer_nama']),
        storeId: _s(m['store_id']),
        status: _s(m['status']),
        alamat: m['alamat'] is Map ? Map<String, dynamic>.from(m['alamat'] as Map) : {},
        kurir: _s(m['kurir']),
        ongkir: _i(m['ongkir']),
        subtotal: _i(m['subtotal']),
        diskon: _i(m['diskon']),
        total: _i(m['total']),
        metode: _s(m['metode']),
        resi: _s(m['resi']),
        dikirimPada: _dtn(m['dikirim_pada']),
        selesaiPada: _dtn(m['selesai_pada']),
        dibuat: _dt(m['dibuat']),
      );
  JsonMap toMap() => {
        'id': id,
        'kode': kode,
        'buyer_id': buyerId,
        'buyer_nama': buyerNama,
        'store_id': storeId,
        'status': status,
        'alamat': alamat,
        'kurir': kurir,
        'ongkir': ongkir,
        'subtotal': subtotal,
        'diskon': diskon,
        'total': total,
        'metode': metode,
        'resi': resi,
        'dikirim_pada': dikirimPada == null ? null : _iso(dikirimPada!),
        'selesai_pada': selesaiPada == null ? null : _iso(selesaiPada!),
        'dibuat': _iso(dibuat),
      };
}

class OrderItem {
  OrderItem({required this.id, required this.orderId, this.productId, required this.nama, required this.harga, this.modal = 0, required this.jumlah, this.ukuran = '', this.gambar = '', this.diulas = false});
  final String id;
  final String orderId;
  final String? productId;
  final String nama;
  final int harga;
  final int modal;
  final int jumlah;
  final String ukuran;
  final String gambar;
  bool diulas;
  int get total => harga * jumlah;
  factory OrderItem.fromMap(JsonMap m) => OrderItem(
        id: _s(m['id']),
        orderId: _s(m['order_id']),
        productId: m['product_id']?.toString(),
        nama: _s(m['nama']),
        harga: _i(m['harga']),
        modal: _i(m['modal']),
        jumlah: _i(m['jumlah']),
        ukuran: _s(m['ukuran']),
        gambar: _s(m['gambar']),
        diulas: m['diulas'] == true,
      );
  JsonMap toMap() => {'id': id, 'order_id': orderId, 'product_id': productId, 'nama': nama, 'harga': harga, 'modal': modal, 'jumlah': jumlah, 'ukuran': ukuran, 'gambar': gambar, 'diulas': diulas};
}

class CartItem {
  CartItem({required this.productId, this.ukuran = '', this.jumlah = 1});
  final String productId;
  final String ukuran;
  int jumlah;
  String get key => '$productId|$ukuran';
  JsonMap toMap() => {'product_id': productId, 'ukuran': ukuran, 'jumlah': jumlah};
  factory CartItem.fromMap(JsonMap m) => CartItem(productId: _s(m['product_id']), ukuran: _s(m['ukuran']), jumlah: _i(m['jumlah']));
}

class CashLine {
  CashLine({required this.productId, required this.nama, required this.harga, required this.modal, this.ukuran = '', this.jumlah = 1});
  final String productId;
  final String nama;
  final int harga;
  final int modal;
  final String ukuran;
  int jumlah;
  String get key => '$productId|$ukuran';
  JsonMap toMap() => {'product_id': productId, 'nama': nama, 'harga': harga, 'modal': modal, 'ukuran': ukuran, 'jumlah': jumlah};
  factory CashLine.fromMap(JsonMap m) =>
      CashLine(productId: _s(m['product_id']), nama: _s(m['nama']), harga: _i(m['harga']), modal: _i(m['modal']), ukuran: _s(m['ukuran']), jumlah: _i(m['jumlah']));
}

class CashSale {
  CashSale({required this.id, required this.storeId, required this.kode, required this.metode, required this.total, this.diterima = 0, this.modal = 0, List<CashLine>? items, DateTime? dibuat})
      : items = items ?? [],
        dibuat = dibuat ?? DateTime.now();
  final String id;
  final String storeId;
  final String kode;
  final String metode;
  final int total;
  final int diterima;
  final int modal;
  final List<CashLine> items;
  final DateTime dibuat;
  int get kembalian => diterima > total ? diterima - total : 0;
  factory CashSale.fromMap(JsonMap m) => CashSale(
        id: _s(m['id']),
        storeId: _s(m['store_id']),
        kode: _s(m['kode']),
        metode: _s(m['metode']),
        total: _i(m['total']),
        diterima: _i(m['diterima']),
        modal: _i(m['modal']),
        items: (m['items'] is List) ? (m['items'] as List).map((e) => CashLine.fromMap(Map<String, dynamic>.from(e as Map))).toList() : [],
        dibuat: _dt(m['dibuat']),
      );
  JsonMap toMap() => {
        'id': id,
        'store_id': storeId,
        'kode': kode,
        'metode': metode,
        'total': total,
        'diterima': diterima,
        'modal': modal,
        'items': items.map((e) => e.toMap()).toList(),
        'dibuat': _iso(dibuat),
      };
}

class FinanceEntry {
  FinanceEntry({required this.id, required this.storeId, required this.jenis, required this.nominal, this.keterangan = '', required this.tanggal, DateTime? dibuat}) : dibuat = dibuat ?? DateTime.now();
  final String id;
  final String storeId;
  final String jenis; // pemasukan | pengeluaran | modal
  final int nominal;
  final String keterangan;
  final DateTime tanggal;
  final DateTime dibuat;
  factory FinanceEntry.fromMap(JsonMap m) => FinanceEntry(
        id: _s(m['id']),
        storeId: _s(m['store_id']),
        jenis: _s(m['jenis']),
        nominal: _i(m['nominal']),
        keterangan: _s(m['keterangan']),
        tanggal: _dt(m['tanggal']),
        dibuat: _dt(m['dibuat']),
      );
  JsonMap toMap() {
    final t = tanggal;
    return {
      'id': id,
      'store_id': storeId,
      'jenis': jenis,
      'nominal': nominal,
      'keterangan': keterangan,
      'tanggal': '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}',
      'dibuat': _iso(dibuat),
    };
  }
}

class Promo {
  Promo({required this.id, required this.storeId, this.productId, required this.jenis, required this.nilai, required this.mulai, required this.selesai, this.target = 'sekitar', this.status = 'aktif', DateTime? dibuat})
      : dibuat = dibuat ?? DateTime.now();
  final String id;
  final String storeId;
  final String? productId;
  final String jenis; // diskon (%) | potongan (Rp) | ongkir
  final int nilai;
  final DateTime mulai;
  final DateTime selesai;
  final String target;
  String status;
  final DateTime dibuat;

  bool berlaku([DateTime? now]) {
    final n = DateTime.now();
    final d = DateTime((now ?? n).year, (now ?? n).month, (now ?? n).day);
    return status == 'aktif' && !d.isBefore(DateTime(mulai.year, mulai.month, mulai.day)) && !d.isAfter(DateTime(selesai.year, selesai.month, selesai.day));
  }

  int hargaSetelah(int harga) => switch (jenis) {
        'diskon' => (harga * (100 - nilai) / 100).round(),
        'potongan' => (harga - nilai).clamp(0, harga),
        _ => harga,
      };
  String get label => switch (jenis) { 'diskon' => 'DISKON $nilai%', 'potongan' => 'HEMAT ${nilai ~/ 1000}RB', _ => 'GRATIS ONGKIR' };

  factory Promo.fromMap(JsonMap m) => Promo(
        id: _s(m['id']),
        storeId: _s(m['store_id']),
        productId: m['product_id']?.toString(),
        jenis: _s(m['jenis']),
        nilai: _i(m['nilai']),
        mulai: _dt(m['mulai']),
        selesai: _dt(m['selesai']),
        target: _s(m['target']),
        status: _s(m['status']),
        dibuat: _dt(m['dibuat']),
      );
  JsonMap toMap() {
    String d(DateTime t) => '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
    return {'id': id, 'store_id': storeId, 'product_id': productId, 'jenis': jenis, 'nilai': nilai, 'mulai': d(mulai), 'selesai': d(selesai), 'target': target, 'status': status, 'dibuat': _iso(dibuat)};
  }
}

class Partnership {
  Partnership({required this.id, required this.storeId, required this.mitra, required this.jenis, this.status = 'menunggu', DateTime? dibuat}) : dibuat = dibuat ?? DateTime.now();
  final String id;
  final String storeId;
  final String mitra;
  final String jenis;
  String status;
  final DateTime dibuat;
  factory Partnership.fromMap(JsonMap m) =>
      Partnership(id: _s(m['id']), storeId: _s(m['store_id']), mitra: _s(m['mitra']), jenis: _s(m['jenis']), status: _s(m['status']), dibuat: _dt(m['dibuat']));
  JsonMap toMap() => {'id': id, 'store_id': storeId, 'mitra': mitra, 'jenis': jenis, 'status': status, 'dibuat': _iso(dibuat)};
}

class ForumTopic {
  ForumTopic({required this.id, this.userId, required this.nama, this.peran = '', required this.kategori, required this.judul, this.isi = '', DateTime? dibuat}) : dibuat = dibuat ?? DateTime.now();
  final String id;
  final String? userId;
  final String nama;
  final String peran;
  final String kategori;
  final String judul;
  final String isi;
  final DateTime dibuat;
  factory ForumTopic.fromMap(JsonMap m) => ForumTopic(
        id: _s(m['id']),
        userId: m['user_id']?.toString(),
        nama: _s(m['nama']),
        peran: _s(m['peran']),
        kategori: _s(m['kategori']),
        judul: _s(m['judul']),
        isi: _s(m['isi']),
        dibuat: _dt(m['dibuat']),
      );
  JsonMap toMap() => {'id': id, 'user_id': userId, 'nama': nama, 'peran': peran, 'kategori': kategori, 'judul': judul, 'isi': isi, 'dibuat': _iso(dibuat)};
}

class ForumReply {
  ForumReply({required this.id, required this.topicId, this.userId, required this.nama, required this.isi, DateTime? dibuat}) : dibuat = dibuat ?? DateTime.now();
  final String id;
  final String topicId;
  final String? userId;
  final String nama;
  final String isi;
  final DateTime dibuat;
  factory ForumReply.fromMap(JsonMap m) =>
      ForumReply(id: _s(m['id']), topicId: _s(m['topic_id']), userId: m['user_id']?.toString(), nama: _s(m['nama']), isi: _s(m['isi']), dibuat: _dt(m['dibuat']));
  JsonMap toMap() => {'id': id, 'topic_id': topicId, 'user_id': userId, 'nama': nama, 'isi': isi, 'dibuat': _iso(dibuat)};
}

class Message {
  Message({required this.id, required this.storeId, required this.buyerId, required this.dari, required this.isi, DateTime? dibuat}) : dibuat = dibuat ?? DateTime.now();
  final String id;
  final String storeId;
  final String buyerId;
  final String dari; // pembeli | penjual
  final String isi;
  final DateTime dibuat;
  factory Message.fromMap(JsonMap m) =>
      Message(id: _s(m['id']), storeId: _s(m['store_id']), buyerId: _s(m['buyer_id']), dari: _s(m['dari']), isi: _s(m['isi']), dibuat: _dt(m['dibuat']));
  JsonMap toMap() => {'id': id, 'store_id': storeId, 'buyer_id': buyerId, 'dari': dari, 'isi': isi, 'dibuat': _iso(dibuat)};
}

class AppNotification {
  AppNotification({required this.id, required this.userId, required this.judul, this.isi = '', this.tujuan = '', this.dibaca = false, DateTime? dibuat}) : dibuat = dibuat ?? DateTime.now();
  final String id;
  final String userId;
  final String judul;
  final String isi;
  final String tujuan; // mis. "pesanan:<id>"
  bool dibaca;
  final DateTime dibuat;
  factory AppNotification.fromMap(JsonMap m) => AppNotification(
        id: _s(m['id']),
        userId: _s(m['user_id']),
        judul: _s(m['judul']),
        isi: _s(m['isi']),
        tujuan: _s(m['tujuan']),
        dibaca: m['dibaca'] == true,
        dibuat: _dt(m['dibuat']),
      );
  JsonMap toMap() => {'id': id, 'user_id': userId, 'judul': judul, 'isi': isi, 'tujuan': tujuan, 'dibaca': dibaca, 'dibuat': _iso(dibuat)};
}
