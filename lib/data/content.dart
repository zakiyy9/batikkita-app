// Konten statis dari desain Figma (artikel, pelatihan, permodalan, mitra, dll).

class Artikel {
  const Artikel(this.id, this.judul, this.menit, this.gambar, this.bagian, this.sumber);
  final String id;
  final String judul;
  final int menit;
  final String gambar;
  final List<(String, String)> bagian;
  final String sumber;
}

const artikelList = [
  Artikel('motif', 'Mengenal 5 motif batik dan maknanya', 6, 'artikel1', [
    ('Parang', 'Garis miring berbentuk huruf S yang tak terputus. Melambangkan semangat yang tidak pernah padam. Dahulu dikenal sebagai motif lingkungan keraton.'),
    ('Kawung', 'Empat bentuk lonjong tersusun simetris, terinspirasi buah aren. Dimaknai sebagai harapan akan hidup yang bersih dan bijaksana.'),
    ('Truntum', 'Taburan bunga kecil seperti bintang. Melambangkan cinta yang tumbuh kembali dan sering dipakai orang tua mempelai.'),
    ('Sidomukti', 'Berisi harapan hidup sejahtera dan berkecukupan. Banyak dipakai dalam upacara pernikahan.'),
    ('Mega mendung', 'Motif awan khas Cirebon dengan gradasi warna. Dimaknai sebagai ajakan untuk tetap tenang dan sabar.'),
  ], 'Foto: Wikimedia Commons (CC BY-SA).'),
  Artikel('foto', 'Foto produk dengan HP agar warna akurat', 4, 'artikel2', [
    ('Pakai cahaya alami', 'Foto di dekat jendela pada pagi atau sore hari. Hindari sinar matahari langsung yang membuat warna pudar dan bayangan keras.'),
    ('Matikan flash', 'Flash memantul di permukaan kain dan mengubah warna malam. Lebih baik tambah cahaya ruangan atau pantulkan cahaya dengan kertas putih.'),
    ('Kunci fokus dan eksposur', 'Ketuk dan tahan bagian kain di layar sampai fokus terkunci, lalu turunkan kecerahan sedikit bila warna terlihat terlalu terang.'),
    ('Gunakan latar netral', 'Latar putih, abu, atau hitam polos membantu kamera membaca warna batik dengan benar.'),
    ('Tunjukkan detail dan skala', 'Tambahkan satu foto dekat motif dan satu foto kain terbentang dengan meteran agar pembeli tahu ukuran aslinya.'),
  ], 'Foto sampul: Wikimedia Commons (CC BY-SA).'),
];

const pelatihan = (
  id: 'pemasaran-daring',
  judul: 'Kelas Pemasaran Daring untuk UMKM Batik',
  waktu: 'Sabtu, 19 Desember 2026, 09.00 WIB',
  tempat: 'Daring lewat aplikasi rapat video',
  peserta: 'Untuk pemilik dan karyawan UMKM',
  materi: ['Memotret kain agar warna sesuai aslinya', 'Menulis deskripsi produk yang jujur dan jelas', 'Memakai promo toko untuk pembeli sekitar'],
);

const kategoriForum = ['Pemasaran', 'Keuangan', 'Produksi'];

const kandidatMitra = [
  ('Pewarna Alam Sogan', 'Pemasok', 'Pemasok pewarna', '2 km'),
  ('Jahit Rapi Trusmi', 'Penjahit', 'Penjahit kemeja', '3 km'),
  ('Galeri Batik Kota', 'Titip jual', 'Titip jual', '6 km'),
];

const pencarianPopuler = ['kemeja', 'kain lasem', 'dress', 'navy', 'hitam putih', 'hijau'];

const motifCari = [
  ('Flora', 'Bunga dan daun khas pesisir', 'flora'),
  ('Kawung', 'Empat bentuk buah aren', 'kawung'),
  ('Aksara', 'Huruf sebagai motif', 'aksara'),
];

const panduanUkuran = [('S', 100, 70, 44), ('M', 104, 72, 46), ('L', 108, 74, 48), ('XL', 112, 76, 50)];

const keteranganCepat = ['Beli kain mori', 'Beli malam (lilin batik)', 'Beli pewarna', 'Ongkos kirim', 'Upah pengrajin', 'Penjualan di pasar', 'Tambahan modal'];

const tagUlasan = ['Kain berkualitas', 'Warna sesuai foto', 'Motif rapi', 'Pengiriman cepat', 'Penjual ramah', 'Kemasan aman'];

const fotoPilihan = [
  'kain_batik_madura_navy_1', 'kain_batik_madura_navy_2', 'kemeja_batik_navy_1', 'kemeja_batik_navy_2', 'kain_batik_madura_abu_1',
  'kain_madura_bunga_putih_1', 'sarung_batik_madura_navy_1', 'selendang_madura_biru_1', 'sarung_bantal_kawung_1', 'kain_batik_lasem_biru_flora_1',
  'kain_batik_lasem_hitam_hijau_1', 'kain_batik_lasem_biru_putih_1', 'kain_madura_navy_abu_1', 'kemeja_batik_aksara_1', 'dress_batik_hijau_biru_1',
  'motif_flora', 'unggulan', 'promo1', 'promo2', 'hero',
];

const bantuanWa = '6281200002026';
const bantuanSurel = 'bantuan@batikkita.id';
const kurUrl = 'https://kur.ekon.go.id';
