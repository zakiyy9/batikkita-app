import 'package:material_ui/material_ui.dart' hide Icons;
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/content.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../util/format.dart';
import '../widgets/common.dart';
import 'account.dart';
import 'buyer_home.dart';
import 'learn.dart';
import 'orders.dart';
import 'product.dart';
import '../theme/icons.dart';

class SellerShell extends StatelessWidget {
  const SellerShell({super.key});
  static final tab = ValueNotifier<int>(0);
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ValueListenableBuilder<int>(
      valueListenable: tab,
      builder: (context, i, _) => Scaffold(
        extendBody: true,
        body: IndexedStack(index: i, children: const [NavPad(DashboardTab()), NavPad(ProductsTab()), NavPad(KasirTab()), NavPad(ReportTab()), NavPad(SellerMoreTab())]),
        bottomNavigationBar: BkNavBar(index: i, onTap: (v) => tab.value = v, items: [
          (Icons.storefront_outlined, 'Toko', s.storeOrders.where((o) => o.status == OrderStatus.dikemas).length),
          (Icons.shopping_bag_outlined, 'Produk', 0),
          (Icons.point_of_sale_outlined, 'Kasir', s.kasirCount),
          (Icons.bar_chart, 'Laporan', 0),
          (Icons.person_outline, 'Akun', 0),
        ]),
      ),
    );
  }
}

(DateTime, DateTime) todayRange() {
  final d = hariSaja(DateTime.now());
  return (d, d.add(const Duration(days: 1)));
}

/// J01 Toko (dasbor).
class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final st = s.myStore!;
    final (a, b) = todayRange();
    final r = s.report(a, b);
    final perlu = s.storeOrders.where((o) => o.status == OrderStatus.dikemas).toList();
    final menipis = s.productsOf(st.id).where((p) => p.stok <= 5).toList()..sort((x, y) => x.stok.compareTo(y.stok));
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: s.refresh,
        child: Constrained(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Halo', style: TextStyle(fontFamily: kFont, fontSize: 14, color: c.text2)), const SizedBox(height: 2), PageTitle(st.nama, plain: true)])),
              CircleIcon(Icons.notifications_none, badge: s.unreadCount, onTap: () => push(context, const NotificationsScreen())),
            ]),
            const SizedBox(height: 14),
            CardBox(
              color: c.highlight,
              border: false,
              onTap: () => SellerShell.tab.value = 3,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Omzet hari ini', style: context.tt.labelSmall!.copyWith(color: c.onHighlight)),
                Text(rupiah(r.omzet), style: context.tt.displayMedium!.copyWith(color: c.onHighlight)),
                Text('${r.nDaring} pesanan daring  |  ${r.nKasir} transaksi kasir', style: context.tt.labelSmall!.copyWith(color: c.onHighlight)),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              for (final q in [
                (Icons.point_of_sale_outlined, 'Kasir', () => SellerShell.tab.value = 2),
                (Icons.add, 'Produk', () => push(context, const ProductFormScreen())),
                (Icons.receipt_long_outlined, 'Catat', () => push(context, const FinanceFormScreen())),
                (Icons.sell_outlined, 'Promo', () => push(context, const PromoListScreen())),
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: CardBox(padding: const EdgeInsets.symmetric(vertical: 14), onTap: q.$3, child: Column(children: [Icon(q.$1), const SizedBox(height: 6), Text(q.$2, style: context.tt.labelSmall!.copyWith(color: c.text))])),
                  ),
                ),
            ]),
            SectionLabel('Perlu dikemas', action: 'Lihat semua', onAction: () => push(context, const IncomingOrdersScreen())),
            if (perlu.isEmpty) Text('Tidak ada pesanan yang perlu dikemas.', style: context.tt.bodySmall) else for (final o in perlu.take(3)) OrderCard(order: o, seller: true, onTap: () => push(context, PackOrderScreen(orderId: o.id))),
            const SectionLabel('Stok menipis'),
            if (menipis.isEmpty) Text('Semua stok aman.', style: context.tt.bodySmall),
            for (final p in menipis.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CardBox(
                  padding: const EdgeInsets.all(10),
                  onTap: () => push(context, ProductFormScreen(product: p)),
                  child: Row(children: [
                    BkImage(p.gambarUtama, width: 44, height: 44, radius: 10),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p.nama, style: context.tt.titleSmall), Text(stokLabel(p.stok), style: context.tt.labelSmall!.copyWith(color: p.stok == 0 ? c.red : null))])),
                    Text('Tambah stok', style: context.tt.titleSmall),
                  ]),
                ),
              ),
            const SizedBox(height: 8),
            MenuRow(icon: Icons.account_balance_outlined, title: 'Butuh tambahan modal?', subtitle: 'Lihat info KUR dan tips mengajukan', onTap: () => push(context, const FundingScreen())),
          ]),
        ),
      ),
    );
  }
}

/// J02 Pesanan masuk.
class IncomingOrdersScreen extends StatefulWidget {
  const IncomingOrdersScreen({super.key});
  @override
  State<IncomingOrdersScreen> createState() => _IncomingOrdersScreenState();
}

class _IncomingOrdersScreenState extends State<IncomingOrdersScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final groups = [
      s.storeOrders.where((o) => o.status == OrderStatus.dikemas).toList(),
      s.storeOrders.where((o) => o.status == OrderStatus.dikirim).toList(),
      s.storeOrders.where((o) => o.status == OrderStatus.selesai).toList(),
    ];
    final empty = ['Belum ada pesanan baru yang perlu dikemas.', 'Belum ada pesanan yang sedang dikirim.', 'Belum ada pesanan selesai.'];
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Masuk'), actions: [IconButton(onPressed: s.refresh, icon: const Icon(Icons.refresh))]),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final (i, t) in ['Perlu dikemas', 'Dikirim', 'Selesai'].indexed)
                Padding(padding: const EdgeInsets.only(right: 8), child: BkChip('$t${groups[i].isEmpty ? '' : ' (${groups[i].length})'}', selected: tab == i, onTap: () => setState(() => tab = i))),
            ]),
          ),
          const SizedBox(height: 16),
          if (groups[tab].isEmpty) Padding(padding: const EdgeInsets.only(top: 40), child: Text(empty[tab], textAlign: TextAlign.center, style: context.tt.bodySmall)),
          for (final o in groups[tab]) OrderCard(order: o, seller: true, onTap: () => push(context, PackOrderScreen(orderId: o.id))),
        ]),
      ),
    );
  }
}

/// J03 / J04 Kemas pesanan, J04b dikirim, J04c selesai.
class PackOrderScreen extends StatefulWidget {
  const PackOrderScreen({super.key, required this.orderId});
  final String orderId;
  @override
  State<PackOrderScreen> createState() => _PackOrderScreenState();
}

class _PackOrderScreenState extends State<PackOrderScreen> {
  final resi = TextEditingController();
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final o = s.orders.firstWhere((x) => x.id == widget.orderId);
    final items = s.itemsOf(o.id);
    final title = switch (o.status) { OrderStatus.dikemas => 'Kemas & Kirim', OrderStatus.dikirim => 'Pesanan Dikirim', OrderStatus.selesai => 'Pesanan Selesai', _ => 'Detail Pesanan' };
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          if (o.status != OrderStatus.dikemas)
            CardBox(
              color: c.card,
              child: Row(children: [
                Container(width: 48, height: 48, decoration: BoxDecoration(color: o.status == OrderStatus.selesai ? c.green : c.navy, shape: BoxShape.circle), child: Icon(o.status == OrderStatus.selesai ? Icons.check : Icons.local_shipping_outlined, color: Colors.white)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    o.status == OrderStatus.selesai ? '#${o.kode} sudah diterima pembeli. Omzet pesanan ini sudah tercatat di Laporan.' : '#${o.kode} sudah diserahkan ke ${o.kurir}. ${s.paketTiba(o) ? 'Paket sudah tiba, menunggu pembeli mengonfirmasi.' : 'Pembeli bisa melacak paket.'}',
                    style: context.tt.bodyMedium,
                  ),
                ),
              ]),
            ),
          const SizedBox(height: 12),
          CardBox(child: Row(children: [
            BkImage(items.firstOrNull?.gambar ?? '', width: 64, height: 64, radius: 12),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${items.fold<int>(0, (a, i) => a + i.jumlah)} barang', style: context.tt.titleMedium),
              Text('Total ${rupiah(o.total)}', style: context.tt.bodySmall),
              Text('#${o.kode} · ${tanggalJam(o.dibuat)}', style: context.tt.labelSmall),
            ])),
          ])),
          const SectionLabel('Isi pesanan'),
          CardBox(child: Column(children: [
            for (final it in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(child: Text('${it.nama} ×${it.jumlah}${it.ukuran.isEmpty ? '' : ' · Ukuran ${it.ukuran}'}', style: context.tt.bodyMedium)),
                  Text(rupiah(it.total), style: context.tt.titleSmall),
                ]),
              ),
          ])),
          const SectionLabel('Kirim ke'),
          CardBox(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${o.alamat['penerima'] ?? o.buyerNama} · ${o.alamat['telepon'] ?? ''}', style: context.tt.titleSmall),
            Text('${o.alamat['alamat'] ?? ''}, ${o.alamat['kota'] ?? ''}', style: context.tt.bodySmall),
          ])),
          const SectionLabel('Kurir dan pembayaran'),
          CardBox(child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(o.kurir, style: context.tt.titleSmall), Text('Pembayaran sudah diterima · ${o.metode}', style: context.tt.labelSmall)])),
            Pill('LUNAS', color: c.green, fg: Colors.white),
          ])),
          if (o.status == OrderStatus.dikemas) ...[
            const SectionLabel('Nomor resi'),
            TextField(
              controller: resi,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Ketik nomor resi dari kurir',
                suffixIcon: IconButton(icon: const Icon(Icons.qr_code_scanner), tooltip: 'Isi otomatis', onPressed: () => setState(() => resi.text = nomorResi())),
              ),
            ),
            const SizedBox(height: 6),
            Text('Isi nomor resi dari kurir atau ketuk ikon pindai untuk mengisi otomatis.', style: context.tt.labelSmall),
            const SizedBox(height: 20),
            Btn('Cetak label kirim', kind: BtnKind.outline, onTap: () => toast(context, 'Label kirim #${o.kode} siap dicetak')),
            const SizedBox(height: 10),
            Btn(resi.text.trim().isEmpty ? 'Isi nomor resi dulu' : 'Kirim pesanan', busy: busy, onTap: resi.text.trim().isEmpty
                ? null
                : () async {
                    setState(() => busy = true);
                    await guard(context, () => s.shipOrder(o, resi.text.trim()), ok: 'Pesanan dikirim. Pelacakan pembeli aktif.');
                    if (mounted) setState(() => busy = false);
                  }),
          ] else ...[
            const SizedBox(height: 16),
            if (o.resi.isNotEmpty) KV('Nomor resi', o.resi),
          ],
          const SizedBox(height: 10),
          Btn('Pesan pembeli', kind: BtnKind.ghost, icon: Icons.chat_bubble_outline, onTap: () => push(context, ChatScreen(storeId: o.storeId, buyerId: o.buyerId, asSeller: true))),
        ]),
      ),
    );
  }
}

/// J05 Produk.
class ProductsTab extends StatefulWidget {
  const ProductsTab({super.key});
  @override
  State<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<ProductsTab> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.productsOf(s.myStore!.id).where((p) => p.nama.toLowerCase().contains(q.toLowerCase())).toList();
    return SafeArea(
      bottom: false,
      child: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
          Row(children: [const Expanded(child: PageTitle('Produk', plain: true)), CircleIcon(Icons.add, onTap: () => push(context, const ProductFormScreen()))]),
          const SizedBox(height: 12),
          TextField(onChanged: (v) => setState(() => q = v), decoration: const InputDecoration(hintText: 'Cari produk toko', prefixIcon: Icon(Icons.search))),
          const SizedBox(height: 14),
          if (list.isEmpty) EmptyState(icon: Icons.inventory_2_outlined, title: 'Belum ada produk', body: 'Tambahkan produk agar tampil di etalase pembeli.', action: 'Tambah produk', onAction: () => push(context, const ProductFormScreen())),
          for (final p in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CardBox(
                padding: const EdgeInsets.all(10),
                onTap: () => push(context, ProductFormScreen(product: p)),
                child: Row(children: [
                  BkImage(p.gambarUtama, width: 60, height: 60, radius: 12),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.nama, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
                    Text(rupiah(p.harga), style: context.tt.titleSmall!.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Row(children: [
                      Pill(stokLabel(p.stok), color: p.stok == 0 ? context.bk.red : null, fg: p.stok == 0 ? Colors.white : null),
                      if (p.pakaiUkuran) ...[const SizedBox(width: 6), Flexible(child: Text(ukuranUrut.where(p.stokUkuran.containsKey).map((u) => '$u ${p.stokUkuran[u]}').join(' · '), style: context.tt.labelSmall))],
                    ]),
                  ])),
                  Text('Ubah', style: context.tt.titleSmall),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}

/// J06 Tambah produk / J07 Ubah produk.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});
  final Product? product;
  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  late final p = widget.product;
  late final nama = TextEditingController(text: p?.nama ?? '');
  late final harga = TextEditingController(text: p == null ? '' : angka(p!.harga));
  late final modal = TextEditingController(text: p == null ? '' : angka(p!.modal));
  late final stok = TextEditingController(text: p == null ? '' : '${p!.stok}');
  late final meta = TextEditingController(text: p == null ? '' : p!.meta.split('·').last.trim());
  late final desk = TextEditingController(text: p?.deskripsi ?? '');
  late String kategori = p?.kategori ?? 'kain';
  late bool ukuran = p?.pakaiUkuran ?? false;
  late final Map<String, int> su = {for (final u in ukuranUrut) u: p?.stokUkuran[u] ?? 0};
  late List<String> gambar = List.of(p?.gambar ?? []);
  late bool favorit = p?.favoritToko ?? false;
  bool busy = false;

  int get totalUkuran => su.values.fold(0, (a, b) => a + b);

  Future<void> editSize(String u) async {
    final ctl = TextEditingController(text: '${su[u]}');
    final v = await showDialog<int>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Stok ukuran $u'),
        content: TextField(controller: ctl, autofocus: true, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '0')),
        actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('Batal')), TextButton(onPressed: () => Navigator.pop(d, int.tryParse(ctl.text.trim()) ?? 0), child: const Text('Simpan'))],
      ),
    );
    if (v != null) setState(() => su[u] = v.clamp(0, 9999));
  }

  Future<void> save() async {
    final s = context.read<AppState>();
    if (nama.text.trim().length < 3) return toast(context, 'Nama produk minimal 3 huruf');
    final h = parseRupiah(harga.text);
    if (h <= 0) return toast(context, 'Isi harga jual');
    if (gambar.isEmpty) return toast(context, 'Pilih minimal satu foto produk');
    final detail = meta.text.trim().isEmpty ? (ukuran ? 'S sampai XL' : '2 m') : meta.text.trim();
    final label = switch (kategori) { 'pakaian' => 'Pakaian', 'aksesori' => 'Aksesori', _ => 'Kain batik tulis' };
    final np = Product(
      id: p?.id ?? newId('prd'),
      storeId: s.myStore!.id,
      nama: nama.text.trim(),
      kategori: kategori,
      harga: h,
      modal: parseRupiah(modal.text),
      meta: '$label · $detail',
      deskripsi: desk.text.trim(),
      stok: ukuran ? totalUkuran : (int.tryParse(stok.text.trim()) ?? 0),
      stokUkuran: ukuran ? Map.of(su) : {},
      gambar: gambar,
      rating: p?.rating ?? 0,
      jumlahUlasan: p?.jumlahUlasan ?? 0,
      terjual: p?.terjual ?? 0,
      favoritToko: favorit,
      dibuat: p?.dibuat,
    );
    setState(() => busy = true);
    await guard(context, () => s.saveProduct(np), ok: p == null ? 'Produk ditambahkan dan langsung tampil di etalase' : 'Perubahan disimpan');
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Scaffold(
      appBar: AppBar(title: Text(p == null ? 'Tambah Produk' : 'Ubah Produk'), actions: [
        if (p != null) IconButton(tooltip: 'Lihat seperti pembeli', onPressed: () => push(context, ProductDetailScreen(productId: p!.id, preview: true)), icon: const Icon(Icons.visibility_outlined)),
      ]),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 32), children: [
          Text('FOTO PRODUK', style: context.tt.labelMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 96,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final g in gambar)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Stack(children: [
                    BkImage(g, width: 96, height: 96, radius: 14),
                    Positioned(right: 2, top: 2, child: InkWell(onTap: () => setState(() => gambar.remove(g)), child: const CircleAvatar(radius: 12, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 14, color: Colors.white)))),
                  ]),
                ),
              InkWell(
                onTap: () async {
                  final pick = await showModalBottomSheet<String>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => SafeArea(
                      child: SizedBox(
                        height: 460,
                        child: Column(children: [
                          const SizedBox(height: 16),
                          Text('PILIH FOTO', style: context.tt.displaySmall),
                          const SizedBox(height: 4),
                          Text('Foto asli membantu pembeli percaya.', style: context.tt.bodySmall),
                          Expanded(
                            child: GridView.count(
                              crossAxisCount: 4,
                              padding: const EdgeInsets.all(16),
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              children: [for (final f in fotoPilihan) InkWell(onTap: () => Navigator.pop(context, f), child: BkImage(f, radius: 10))],
                            ),
                          ),
                        ]),
                      ),
                    ),
                  );
                  if (pick != null && !gambar.contains(pick)) setState(() => gambar.add(pick));
                },
                child: Container(width: 96, height: 96, decoration: BoxDecoration(color: c.card2, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.borderStrong)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.photo_camera_outlined), Text('Tambah', style: context.tt.labelSmall)])),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Field(label: 'Nama produk', controller: nama, hint: 'Contoh: Kemeja Batik Navy'),
          Text('KATEGORI', style: context.tt.labelMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final k in [('kain', 'Kain'), ('pakaian', 'Pakaian'), ('aksesori', 'Aksesori')])
              BkChip(k.$2, selected: kategori == k.$1, onTap: () => setState(() {
                    kategori = k.$1;
                    if (k.$1 == 'pakaian' && p == null) ukuran = true;
                    if (k.$1 != 'pakaian') ukuran = false;
                  })),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: Field(label: 'Harga jual', controller: harga, hint: 'Rp420.000', keyboard: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: Field(label: 'Harga modal', controller: modal, hint: 'Rp210.000', keyboard: TextInputType.number)),
          ]),
          if (kategori == 'pakaian')
            SwitchListTile(contentPadding: EdgeInsets.zero, value: ukuran, onChanged: (v) => setState(() => ukuran = v), title: const Text('Pakai ukuran S, M, L, XL'), subtitle: const Text('Pembeli wajib memilih ukuran')),
          if (ukuran) ...[
            Text('STOK PER UKURAN · KETUK UNTUK ISI', style: context.tt.labelMedium),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [for (final u in ukuranUrut) BkChip('$u  ${su[u]}', selected: su[u]! > 0, onTap: () => editSize(u))]),
            const SizedBox(height: 8),
            Text('Total stok: $totalUkuran (otomatis dari jumlah semua ukuran)', style: context.tt.labelSmall),
            const SizedBox(height: 16),
          ] else
            Field(label: 'Stok', controller: stok, hint: '0', keyboard: TextInputType.number),
          Field(label: kategori == 'pakaian' && ukuran ? 'Keterangan ukuran' : 'Panjang / ukuran', controller: meta, hint: ukuran ? 'S sampai XL' : 'Contoh: 2 m atau 40 x 40 cm'),
          Field(label: 'Deskripsi', controller: desk, maxLines: 4, hint: 'Motif, warna, bahan, cara merawat'),
          SwitchListTile(contentPadding: EdgeInsets.zero, value: favorit, onChanged: (v) => setState(() => favorit = v), title: const Text('Tampilkan di etalase favorit')),
          Text('Harga modal dipakai untuk menghitung laba dan tidak tampil ke pembeli. Produk baru langsung muncul di daftar Produk dan Kasir.', style: context.tt.labelSmall),
          const SizedBox(height: 20),
          Btn(p == null ? 'Simpan produk' : 'Simpan perubahan', busy: busy, onTap: save),
          if (p != null) ...[
            const SizedBox(height: 10),
            Btn('Kosongkan stok', kind: BtnKind.outline, onTap: () => setState(() {
                  stok.text = '0';
                  for (final u in ukuranUrut) {
                    su[u] = 0;
                  }
                })),
            const SizedBox(height: 10),
            Btn('Hapus produk', kind: BtnKind.danger, onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (d) => AlertDialog(title: const Text('Hapus produk?'), content: const Text('Produk tidak tampil lagi di etalase dan kasir.'), actions: [
                  TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Batal')),
                  TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Hapus')),
                ]),
              );
              if (ok == true && context.mounted) {
                await guard(context, () => context.read<AppState>().deleteProduct(p!), ok: 'Produk dihapus');
                if (context.mounted) Navigator.pop(context);
              }
            }),
          ],
        ]),
      ),
    );
  }
}

/// J08 Kasir.
class KasirTab extends StatefulWidget {
  const KasirTab({super.key});
  @override
  State<KasirTab> createState() => _KasirTabState();
}

class _KasirTabState extends State<KasirTab> {
  String q = '';
  String ukuran = '';
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final list = s.productsOf(s.myStore!.id).where((p) => p.nama.toLowerCase().contains(q.toLowerCase())).toList();
    return SafeArea(
      bottom: false,
      child: Constrained(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 12), children: [
              const PageTitle('Kasir', plain: true),
              const SizedBox(height: 12),
              TextField(onChanged: (v) => setState(() => q = v), decoration: const InputDecoration(hintText: 'Cari produk', prefixIcon: Icon(Icons.search))),
              const SizedBox(height: 10),
              Row(children: [
                for (final u in ukuranUrut) Padding(padding: const EdgeInsets.only(right: 8), child: BkChip(u, selected: ukuran == u, onTap: () => setState(() => ukuran = ukuran == u ? '' : u))),
              ]),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.45,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  for (final p in list)
                    Builder(builder: (_) {
                      final n = s.kasirQty(p.id);
                      final habis = p.pakaiUkuran ? (ukuran.isNotEmpty && p.stokUkuranOf(ukuran) - s.kasir.where((l) => l.productId == p.id && l.ukuran == ukuran).fold<int>(0, (a, l) => a + l.jumlah) <= 0) : p.stok - n <= 0;
                      return Opacity(
                        opacity: habis ? 0.4 : 1,
                        child: CardBox(
                          padding: const EdgeInsets.all(8),
                          onTap: () {
                            final e = s.kasirAdd(p, ukuran: p.pakaiUkuran ? ukuran : '');
                            if (e != null) toast(context, e == 'Pilih ukuran dulu' ? 'Pilih ukuran baju dulu (S/M/L/XL)' : e);
                          },
                          border: n > 0,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Badge(isLabelVisible: n > 0, label: Text('$n'), backgroundColor: c.navy, child: BkImage(p.gambarUtama, width: 48, height: 48, radius: 10)),
                              const SizedBox(width: 8),
                              Expanded(child: Text(p.nama, maxLines: 3, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall!.copyWith(fontSize: 12))),
                            ]),
                            const Spacer(),
                            Row(children: [
                              Expanded(child: Text(rupiah(s.hargaOf(p)), style: context.tt.titleSmall!.copyWith(fontSize: 12, fontWeight: FontWeight.w700))),
                              Container(width: 36, height: 36, decoration: BoxDecoration(color: c.navy, shape: BoxShape.circle), child: const Icon(Icons.add, size: 22, color: Color(0xFFF2F1EC))),
                            ]),
                          ]),
                        ),
                      );
                    }),
                ],
              ),
            ]),
          ),
          Container(
            decoration: BoxDecoration(color: c.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), border: Border(top: BorderSide(color: c.border))),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('TRANSAKSI', style: context.tt.labelMedium),
                const Spacer(),
                if (s.kasir.isNotEmpty) InkWell(onTap: s.kasirClear, child: Text('Kosongkan', style: context.tt.titleSmall!.copyWith(color: c.red))),
              ]),
              const SizedBox(height: 8),
              if (s.kasir.isEmpty)
                Text('Belum ada barang. Ketuk produk untuk menambah.', style: context.tt.bodySmall)
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 130),
                  child: ListView(shrinkWrap: true, children: [
                    for (final l in List.of(s.kasir))
                      Row(children: [
                        Expanded(child: Text('${l.nama}${l.ukuran.isEmpty ? '' : ' · ${l.ukuran}'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.bodyMedium)),
                        IconButton(visualDensity: VisualDensity.compact, onPressed: () => s.kasirChange(l, -1), icon: const Icon(Icons.remove, size: 18)),
                        Text('${l.jumlah}', style: context.tt.titleSmall),
                        IconButton(visualDensity: VisualDensity.compact, onPressed: () {
                          final e = s.kasirAdd(s.productById(l.productId)!, ukuran: l.ukuran);
                          if (e != null) toast(context, e);
                        }, icon: const Icon(Icons.add, size: 18)),
                        SizedBox(width: 90, child: Text(rupiah(l.harga * l.jumlah), textAlign: TextAlign.right, style: context.tt.titleSmall)),
                      ]),
                  ]),
                ),
              const Divider(height: 16),
              Row(children: [Text('Total', style: context.tt.titleMedium), const Spacer(), Text(rupiah(s.kasirTotal), style: context.tt.displaySmall)]),
              const SizedBox(height: 10),
              Btn(s.kasir.isEmpty ? 'Bayar' : 'Bayar ${rupiah(s.kasirTotal)}', onTap: s.kasir.isEmpty ? null : () => showPayMethod(context)),
            ]),
          ),
        ]),
      ),
    );
  }
}

void showPayMethod(BuildContext context) => showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('METODE BAYAR', style: context.tt.displaySmall),
            const SizedBox(height: 16),
            MenuRow(icon: Icons.payments_outlined, title: 'Tunai', subtitle: 'Hitung kembalian otomatis', onTap: () {
              Navigator.pop(context);
              push(context, const CashPayScreen());
            }),
            MenuRow(icon: Icons.qr_code_2, title: 'QRIS', subtitle: 'Pembeli memindai kode QR toko', onTap: () {
              Navigator.pop(context);
              push(context, const QrisPayScreen());
            }),
          ]),
        ),
      ),
    );

/// J11 Terima tunai.
class CashPayScreen extends StatefulWidget {
  const CashPayScreen({super.key});
  @override
  State<CashPayScreen> createState() => _CashPayScreenState();
}

class _CashPayScreenState extends State<CashPayScreen> {
  String digits = '';
  bool busy = false;
  int get diterima => int.tryParse(digits) ?? 0;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final total = s.kasirTotal;
    final cukup = diterima >= total && total > 0;
    final saran = {total, ((total + 49999) ~/ 50000) * 50000, ((total + 99999) ~/ 100000) * 100000}.toList()..sort();
    return Scaffold(
      appBar: AppBar(title: const Text('Terima Tunai')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          KV('Total belanja', rupiah(total), bold: true),
          const SectionLabel('Uang diterima'),
          CardBox(child: Text(rupiah(diterima), style: context.tt.displayMedium)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [for (final v in saran) BkChip(rupiah(v), onTap: () => setState(() => digits = '$v'))]),
          const SizedBox(height: 10),
          KV('Kembalian', cukup ? rupiah(diterima - total) : '-', vColor: cukup ? context.bk.green : context.bk.red),
          if (!cukup && diterima > 0) Text('Uang yang diterima kurang ${rupiah(total - diterima)}', style: context.tt.labelSmall!.copyWith(color: context.bk.red)),
          const SizedBox(height: 12),
          Numpad(onKey: (k) => setState(() {
                if (k == 'hapus') {
                  if (digits.isNotEmpty) digits = digits.substring(0, digits.length - 1);
                } else if (digits.length < 10) {
                  digits = (digits + k).replaceFirst(RegExp(r'^0+'), '');
                }
              })),
          const SizedBox(height: 16),
          Btn('Selesaikan transaksi', busy: busy, onTap: !cukup
              ? null
              : () async {
                  setState(() => busy = true);
                  try {
                    final sale = await s.kasirPay('Tunai', diterima);
                    if (context.mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ReceiptScreen(saleId: sale.id)));
                  } catch (e) {
                    if (context.mounted) toast(context, e.toString());
                    if (mounted) setState(() => busy = false);
                  }
                }),
        ]),
      ),
    );
  }
}

/// J12 Terima QRIS.
class QrisPayScreen extends StatefulWidget {
  const QrisPayScreen({super.key});
  @override
  State<QrisPayScreen> createState() => _QrisPayScreenState();
}

class _QrisPayScreenState extends State<QrisPayScreen> {
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Terima QRIS')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Center(child: Text(rupiah(s.kasirTotal), style: context.tt.displayMedium)),
          const SizedBox(height: 16),
          Center(child: FakeQr('${s.myStore!.id}${s.kasirTotal}', size: 220)),
          const SizedBox(height: 12),
          Text('Tunjukkan kode ini ke pembeli. Tekan konfirmasi setelah pembayaran masuk.', textAlign: TextAlign.center, style: context.tt.bodySmall),
          const SizedBox(height: 20),
          Btn('Pembayaran diterima', busy: busy, onTap: s.kasir.isEmpty
              ? null
              : () async {
                  setState(() => busy = true);
                  try {
                    final sale = await s.kasirPay('QRIS', s.kasirTotal);
                    if (context.mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ReceiptScreen(saleId: sale.id)));
                  } catch (e) {
                    if (context.mounted) toast(context, e.toString());
                    if (mounted) setState(() => busy = false);
                  }
                }),
        ]),
      ),
    );
  }
}

/// J13 Struk.
class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key, required this.saleId});
  final String saleId;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final sale = s.cashSales.firstWhere((x) => x.id == saleId);
    return Scaffold(
      appBar: AppBar(title: const Text('Struk'), automaticallyImplyLeading: false),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Center(child: Container(width: 64, height: 64, decoration: BoxDecoration(color: context.bk.green, shape: BoxShape.circle), child: const Icon(Icons.check, color: Colors.white, size: 34))),
          const SizedBox(height: 12),
          Center(child: Text('TRANSAKSI BERHASIL', style: context.tt.displaySmall)),
          const SizedBox(height: 16),
          CardBox(
            color: Colors.white,
            child: DefaultTextStyle(
              style: const TextStyle(fontFamily: kFont, color: Colors.black, fontSize: 13),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Center(child: Text(s.myStore!.nama.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                Center(child: Text(s.myStore!.lokasi)),
                const SizedBox(height: 8),
                Text('#${sale.kode} · ${tanggalJam(sale.dibuat)}'),
                const Divider(color: Colors.black26),
                for (final l in sale.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(children: [Expanded(child: Text('${l.nama}${l.ukuran.isEmpty ? '' : ' (${l.ukuran})'} x${l.jumlah}')), Text(rupiah(l.harga * l.jumlah))]),
                  ),
                const Divider(color: Colors.black26),
                Row(children: [const Expanded(child: Text('Total', style: TextStyle(fontWeight: FontWeight.w700))), Text(rupiah(sale.total), style: const TextStyle(fontWeight: FontWeight.w700))]),
                Row(children: [Expanded(child: Text('Dibayar (${sale.metode})')), Text(rupiah(sale.diterima))]),
                if (sale.kembalian > 0) Row(children: [const Expanded(child: Text('Kembalian')), Text(rupiah(sale.kembalian))]),
                const SizedBox(height: 8),
                const Center(child: Text('Terima kasih telah berbelanja batik lokal')),
              ]),
            ),
          ),
          const SizedBox(height: 20),
          Btn('Bagikan struk', kind: BtnKind.outline, onTap: () => toast(context, 'Struk #${sale.kode} siap dibagikan')),
          const SizedBox(height: 10),
          Btn('Transaksi baru', onTap: () => Navigator.pop(context)),
          const SizedBox(height: 10),
          Btn('Lihat laporan', kind: BtnKind.ghost, onTap: () {
            Navigator.pop(context);
            SellerShell.tab.value = 3;
          }),
        ]),
      ),
    );
  }
}

/// J14 Laporan.
class ReportTab extends StatefulWidget {
  const ReportTab({super.key});
  @override
  State<ReportTab> createState() => _ReportTabState();
}

(DateTime, DateTime) periodRange(int p) {
  final now = DateTime.now();
  final today = hariSaja(now);
  return switch (p) {
    0 => (today, today.add(const Duration(days: 1))),
    1 => (today.subtract(Duration(days: today.weekday - 1)), today.add(const Duration(days: 1))),
    2 => (DateTime(now.year, now.month), today.add(const Duration(days: 1))),
    _ => (DateTime(now.year), today.add(const Duration(days: 1))),
  };
}

class _ReportTabState extends State<ReportTab> {
  int period = 0;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final (a, b) = periodRange(period);
    final r = s.report(a, b);
    final today = hariSaja(DateTime.now());
    final days = [for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))];
    final vals = [for (final d in days) s.report(d, d.add(const Duration(days: 1))).omzet];
    final ledger = s.ledger();
    final label = ['hari ini', 'minggu ini', 'bulan ini'][period];
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: s.refresh,
        child: Constrained(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
            Row(children: [const Expanded(child: PageTitle('Laporan', plain: true)), TextButton.icon(onPressed: s.refresh, icon: const Icon(Icons.refresh, size: 18), label: const Text('Perbarui'))]),
            const SizedBox(height: 12),
            Row(children: [for (final (i, t) in ['Hari ini', 'Minggu ini', 'Bulan ini'].indexed) Padding(padding: const EdgeInsets.only(right: 8), child: BkChip(t, selected: period == i, onTap: () => setState(() => period = i)))]),
            const SizedBox(height: 14),
            CardBox(
              color: c.highlight,
              border: false,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Omzet $label', style: context.tt.labelSmall!.copyWith(color: c.onHighlight)),
                Text(rupiah(r.omzet), style: context.tt.displayMedium!.copyWith(color: c.onHighlight)),
                Text('${r.nDaring} pesanan daring  |  ${r.nKasir} transaksi kasir', style: context.tt.labelSmall!.copyWith(color: c.onHighlight)),
              ]),
            ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: CardBox(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Pemasukan', style: context.tt.labelSmall), Text(rupiah(r.omzet), style: context.tt.titleMedium!.copyWith(color: c.green))]))),
              const SizedBox(width: 10),
              Expanded(child: CardBox(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Pengeluaran', style: context.tt.labelSmall), Text(rupiah(r.pengeluaran), style: context.tt.titleMedium!.copyWith(color: c.red))]))),
            ]),
            const SectionLabel('Omzet 7 hari'),
            CardBox(child: BarChart(values: vals, labels: [for (final d in days) hariPendek[d.weekday - 1]])),
            SectionLabel('Catatan terakhir', action: '+ Catat', onAction: () => push(context, const FinanceFormScreen())),
            if (ledger.isEmpty) Text('Belum ada catatan.', style: context.tt.bodySmall),
            for (final e in ledger.take(8))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CardBox(
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(e.$2, style: context.tt.titleSmall), Text('${e.$3}  |  ${waktuLalu(e.$1)}', style: context.tt.labelSmall)])),
                    Text(e.$4 < 0 ? rupiah(e.$4) : rupiah(e.$4, sign: true), style: context.tt.titleSmall!.copyWith(color: e.$4 < 0 ? c.red : c.green)),
                  ]),
                ),
              ),
            const SizedBox(height: 8),
            Btn('Laba rugi', kind: BtnKind.outline, onTap: () => push(context, const ProfitLossScreen())),
          ]),
        ),
      ),
    );
  }
}

/// J16 Catat keuangan.
class FinanceFormScreen extends StatefulWidget {
  const FinanceFormScreen({super.key, this.jenis = 'pengeluaran'});
  final String jenis;
  @override
  State<FinanceFormScreen> createState() => _FinanceFormScreenState();
}

class _FinanceFormScreenState extends State<FinanceFormScreen> {
  late String jenis = widget.jenis;
  String digits = '';
  final ket = TextEditingController();
  DateTime tanggal = hariSaja(DateTime.now());
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    final nominal = int.tryParse(digits) ?? 0;
    final today = hariSaja(DateTime.now());
    return Scaffold(
      appBar: AppBar(title: const Text('Catat Keuangan')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          Text('JENIS CATATAN', style: context.tt.labelMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [for (final j in [('pemasukan', 'Pemasukan'), ('pengeluaran', 'Pengeluaran'), ('modal', 'Modal')]) BkChip(j.$2, selected: jenis == j.$1, onTap: () => setState(() => jenis = j.$1))]),
          const SectionLabel('Nominal'),
          CardBox(child: Text(rupiah(nominal), style: context.tt.displaySmall)),
          const SectionLabel('Keterangan'),
          TextField(controller: ket, decoration: const InputDecoration(hintText: 'Contoh: beli kain mori 10 m')),
          const SizedBox(height: 8),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [for (final k in keteranganCepat) Padding(padding: const EdgeInsets.only(right: 8), child: BkChip(k, onTap: () => setState(() => ket.text = k)))])),
          const SizedBox(height: 12),
          CardBox(
            onTap: () async {
              final d = await showDatePicker(context: context, initialDate: tanggal, firstDate: DateTime(today.year - 1), lastDate: today);
              if (d != null) setState(() => tanggal = d);
            },
            child: Row(children: [const Icon(Icons.event_outlined), const SizedBox(width: 10), Text(hariSama(tanggal, today) ? 'Hari ini, ${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}' : tanggalHari(tanggal), style: context.tt.titleSmall)]),
          ),
          const SizedBox(height: 12),
          Numpad(onKey: (k) => setState(() {
                if (k == 'hapus') {
                  if (digits.isNotEmpty) digits = digits.substring(0, digits.length - 1);
                } else if (digits.length < 10) {
                  digits = (digits + k).replaceFirst(RegExp(r'^0+'), '');
                }
              })),
          const SizedBox(height: 16),
          Btn('Simpan catatan', busy: busy, onTap: nominal <= 0
              ? null
              : () async {
                  setState(() => busy = true);
                  await guard(context, () => context.read<AppState>().addFinance(jenis, nominal, ket.text, tanggal), ok: 'Catatan tersimpan');
                  if (context.mounted) Navigator.pop(context);
                }),
        ]),
      ),
    );
  }
}

/// J19 Laba rugi.
class ProfitLossScreen extends StatefulWidget {
  const ProfitLossScreen({super.key});
  @override
  State<ProfitLossScreen> createState() => _ProfitLossScreenState();
}

class _ProfitLossScreenState extends State<ProfitLossScreen> {
  int period = 2;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final (a, b) = periodRange(period);
    final r = s.report(a, b);
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Laba Rugi')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          Row(children: [for (final p in [(1, 'Minggu ini'), (2, 'Bulan ini'), (3, 'Tahun ini')]) Padding(padding: const EdgeInsets.only(right: 8), child: BkChip(p.$2, selected: period == p.$1, onTap: () => setState(() => period = p.$1)))]),
          const SizedBox(height: 14),
          Text(period == 3 ? '${now.year}' : '${bulan[now.month - 1]} ${now.year}', style: context.tt.titleLarge),
          Text('dihitung otomatis dari kasir, pesanan, dan catatan.', style: context.tt.bodySmall),
          const SizedBox(height: 14),
          CardBox(child: Column(children: [
            KV('Pendapatan penjualan', rupiah(r.omzet)),
            Padding(padding: const EdgeInsets.only(left: 12), child: KV('Dari kasir & catatan', rupiah(r.kasir + r.catatMasuk))),
            Padding(padding: const EdgeInsets.only(left: 12), child: KV('Dari pesanan daring', rupiah(r.daring))),
            const Divider(height: 20),
            KV('Modal barang terjual', rupiah(-r.modalTerjual), vColor: c.red),
            KV('Biaya operasional', rupiah(-r.pengeluaran), vColor: c.red),
            const Divider(height: 20),
            KV('LABA BERSIH', rupiah(r.laba), bold: true, vColor: r.laba >= 0 ? c.green : c.red),
          ])),
          const SizedBox(height: 10),
          Text('Laba bersih = pendapatan − modal barang terjual − biaya operasional. Modal diambil dari harga modal tiap produk.', style: context.tt.labelSmall),
          const SizedBox(height: 20),
          Btn('Unduh laporan PDF', kind: BtnKind.outline, onTap: () => toast(context, 'Laporan laba rugi disiapkan untuk diunduh')),
          const SizedBox(height: 10),
          Btn('Catat pengeluaran', onTap: () => push(context, const FinanceFormScreen())),
        ]),
      ),
    );
  }
}

/// J20 Lainnya (akun penjual).
class SellerMoreTab extends StatelessWidget {
  const SellerMoreTab({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final st = s.myStore!;
    final perlu = s.storeOrders.where((o) => o.status == OrderStatus.dikemas).length;
    final buyers = s.messages.where((m) => m.storeId == st.id).map((m) => m.buyerId).toSet();
    return SafeArea(
      bottom: false,
      child: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
          const PageTitle('Akun', plain: true),
          const SizedBox(height: 16),
          CardBox(
            onTap: () => push(context, const StoreProfileEditScreen()),
            child: Row(children: [
              Avatar(image: st.avatar, nama: st.nama, size: 56),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(st.nama, style: context.tt.titleMedium), Text('Ubah profil toko', style: context.tt.labelSmall)])),
              const Icon(Icons.chevron_right),
            ]),
          ),
          const SizedBox(height: 12),
          MenuRow(icon: Icons.visibility_outlined, title: 'Lihat toko seperti pembeli', onTap: () => push(context, StoreScreen(storeId: st.id))),
          MenuRow(icon: Icons.inventory_2_outlined, title: 'Pesanan masuk', subtitle: perlu == 0 ? 'Belum ada pesanan baru' : '$perlu perlu dikemas', onTap: () => push(context, const IncomingOrdersScreen())),
          MenuRow(icon: Icons.chat_bubble_outline, title: 'Pesan pembeli', subtitle: buyers.isEmpty ? 'Belum ada pesan' : '${buyers.length} percakapan', onTap: () => push(context, const BuyerChatsScreen())),
          MenuRow(icon: Icons.sell_outlined, title: 'Promo dan diskon', subtitle: 'Tampil ke pembeli sekitar', onTap: () => push(context, const PromoListScreen())),
          MenuRow(icon: Icons.handshake_outlined, title: 'Kemitraan UMKM', subtitle: 'Pemasok, penjahit, titip jual', onTap: () => push(context, const PartnershipScreen())),
          MenuRow(icon: Icons.account_balance_outlined, title: 'Info permodalan', subtitle: 'KUR dan tips', onTap: () => push(context, const FundingScreen())),
          MenuRow(icon: Icons.school_outlined, title: 'Belajar dan komunitas', subtitle: 'Pelatihan, artikel, forum', onTap: () => push(context, const LearnScreen())),
          MenuRow(icon: Icons.shopping_bag_outlined, title: 'Beralih ke akun pembeli', subtitle: 'Belanja batik dari toko lain', onTap: () => s.setMode('pembeli')),
          MenuRow(
            icon: s.themeMode == ThemeMode.light ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            title: 'Tampilan',
            subtitle: switch (s.themeMode) { ThemeMode.light => 'Mode terang', ThemeMode.dark => 'Mode gelap', _ => 'Ikuti pengaturan HP' },
            onTap: () => showThemePicker(context),
          ),
          MenuRow(icon: Icons.logout, title: 'Keluar', danger: true, trailing: const SizedBox(), onTap: () async {
            await s.signOut();
            SellerShell.tab.value = 0;
            if (context.mounted) toast(context, 'Kamu sudah keluar dari akun');
          }),
          const SizedBox(height: 12),
          Center(child: Text('Batik Kita 1.0 · ${s.backend.label}', style: context.tt.labelSmall)),
        ]),
      ),
    );
  }
}

class BuyerChatsScreen extends StatelessWidget {
  const BuyerChatsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final st = s.myStore!;
    final byBuyer = <String, Message>{};
    for (final m in s.messages.where((m) => m.storeId == st.id)) {
      byBuyer[m.buyerId] = m;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Pesan Pembeli'), actions: [IconButton(onPressed: s.refresh, icon: const Icon(Icons.refresh))]),
      body: Constrained(
        child: byBuyer.isEmpty
            ? const EmptyState(icon: Icons.chat_bubble_outline, title: 'Belum ada pesan', body: 'Pertanyaan pembeli tentang produk dan pesanan akan muncul di sini.')
            : ListView(padding: const EdgeInsets.all(20), children: [
                for (final e in byBuyer.entries)
                  MenuRow(
                    icon: Icons.person_outline,
                    title: s.orders.where((o) => o.buyerId == e.key).firstOrNull?.buyerNama ?? 'Pembeli',
                    subtitle: e.value.isi,
                    onTap: () => push(context, ChatScreen(storeId: st.id, buyerId: e.key, asSeller: true)),
                  ),
              ]),
      ),
    );
  }
}

/// J21 Promo.
class PromoListScreen extends StatelessWidget {
  const PromoListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.myPromos;
    return Scaffold(
      appBar: AppBar(title: const Text('Promo dan Diskon')),
      body: Constrained(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(20), children: [
              Text('Promo aktif tampil di halaman Produk Sekitar untuk pembeli di dekat toko Anda.', style: context.tt.bodySmall),
              const SizedBox(height: 16),
              if (list.isEmpty) Text('Belum ada promo. Ketuk Buat Promo Baru untuk membuat promo pertama.', style: context.tt.bodyMedium),
              for (final p in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CardBox(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [Pill(p.label), const Spacer(), Text(p.status == 'aktif' ? (p.berlaku() ? 'AKTIF' : 'TERJADWAL') : p.status.toUpperCase(), style: context.tt.labelMedium)]),
                      const SizedBox(height: 8),
                      Text(p.productId == null ? 'Semua produk' : (s.productById(p.productId)?.nama ?? ''), style: context.tt.titleSmall),
                      Text('${tanggalPendek(p.mulai)} sampai ${tanggalPendek(p.selesai)} · ${p.target == 'sekitar' ? 'Pembeli sekitar' : 'Semua pembeli'}', style: context.tt.labelSmall),
                      if (p.status == 'aktif') Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => guard(context, () => s.endPromo(p), ok: 'Promo dihentikan'), child: const Text('Hentikan'))),
                      if (p.status == 'draf')
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(onPressed: () => guard(context, () => s.publishPromo(p), ok: 'Promo diterbitkan'), child: const Text('Terbitkan')),
                        ),
                    ]),
                  ),
                ),
            ]),
          ),
          SafeArea(top: false, child: Padding(padding: const EdgeInsets.all(20), child: Btn('Buat promo baru', onTap: () => push(context, const PromoFormScreen())))),
        ]),
      ),
    );
  }
}

/// J22 Buat promo.
class PromoFormScreen extends StatefulWidget {
  const PromoFormScreen({super.key});
  @override
  State<PromoFormScreen> createState() => _PromoFormScreenState();
}

class _PromoFormScreenState extends State<PromoFormScreen> {
  String jenis = 'diskon';
  String? productId;
  int nilai = 15;
  int periode = 0;
  String target = 'sekitar';
  static const periods = [('1 minggu, mulai hari ini', 7), ('Sampai akhir bulan', -1), ('Hari ini saja', 1), ('Akhir pekan', -2)];

  (DateTime, DateTime) range() {
    final t = hariSaja(DateTime.now());
    return switch (periods[periode].$2) {
      -1 => (t, DateTime(t.year, t.month + 1, 0)),
      -2 => (t.add(Duration(days: (6 - t.weekday) % 7)), t.add(Duration(days: (6 - t.weekday) % 7 + 1))),
      final d => (t, t.add(Duration(days: d - 1))),
    };
  }

  Future<void> save(String status) async {
    final s = context.read<AppState>();
    final (a, b) = range();
    final p = Promo(id: newId('prm'), storeId: s.myStore!.id, productId: jenis == 'ongkir' ? null : productId, jenis: jenis, nilai: jenis == 'potongan' ? nilai * 1000 : nilai, mulai: a, selesai: b, target: target, status: status);
    await guard(context, () => s.savePromo(p), ok: status == 'aktif' ? 'Promo diterbitkan' : 'Promo disimpan sebagai draf');
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final prods = s.productsOf(s.myStore!.id);
    productId ??= prods.firstOrNull?.id;
    final p = s.productById(productId);
    final (a, b) = range();
    final preview = p == null ? 0 : (jenis == 'diskon' ? (p.harga * (100 - nilai) / 100).round() : (p.harga - nilai * 1000).clamp(0, p.harga));
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Promo')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          Text('JENIS PROMO', style: context.tt.labelMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [for (final j in [('diskon', 'Diskon %'), ('potongan', 'Potongan'), ('ongkir', 'Gratis ongkir')]) BkChip(j.$2, selected: jenis == j.$1, onTap: () => setState(() {
                    jenis = j.$1;
                    nilai = j.$1 == 'diskon' ? 15 : 25;
                  }))]),
          if (jenis != 'ongkir') ...[
            const SectionLabel('Produk'),
            DropdownButtonFormField<String>(
              initialValue: productId,
              items: [for (final x in prods) DropdownMenuItem(value: x.id, child: Text('${x.nama} · ${rupiah(x.harga)}', overflow: TextOverflow.ellipsis))],
              onChanged: (v) => setState(() => productId = v),
            ),
            SectionLabel(jenis == 'diskon' ? 'Besar diskon' : 'Besar potongan'),
            Row(children: [
              IconButton.filledTonal(onPressed: () => setState(() => nilai = (nilai - (jenis == 'diskon' ? 5 : 5)).clamp(5, jenis == 'diskon' ? 90 : 500)), icon: const Icon(Icons.remove)),
              Expanded(child: Text(jenis == 'diskon' ? '$nilai%' : rupiah(nilai * 1000), textAlign: TextAlign.center, style: context.tt.displaySmall)),
              IconButton.filledTonal(onPressed: () => setState(() => nilai = (nilai + 5).clamp(5, jenis == 'diskon' ? 90 : 500)), icon: const Icon(Icons.add)),
            ]),
          ],
          const SectionLabel('Periode'),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final (i, x) in periods.indexed) BkChip(x.$1, selected: periode == i, onTap: () => setState(() => periode = i))]),
          const SizedBox(height: 6),
          Text('${tanggalPendek(a)} sampai ${tanggalPendek(b)}', style: context.tt.labelSmall),
          const SectionLabel('Tampilkan ke'),
          Wrap(spacing: 8, children: [for (final t in [('sekitar', 'Pembeli sekitar'), ('semua', 'Semua pembeli')]) BkChip(t.$2, selected: target == t.$1, onTap: () => setState(() => target = t.$1))]),
          if (jenis != 'ongkir' && p != null) ...[
            const SizedBox(height: 16),
            CardBox(color: context.bk.highlight, border: false, child: Row(children: [
              Text('Pratinjau harga', style: context.tt.labelSmall!.copyWith(color: context.bk.onHighlight)),
              const Spacer(),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(rupiah(preview), style: context.tt.displaySmall!.copyWith(color: context.bk.onHighlight)),
                Text('dari ${rupiah(p.harga)}', style: context.tt.labelSmall!.copyWith(color: context.bk.onHighlight)),
              ]),
            ])),
          ],
          const SizedBox(height: 20),
          Btn('Simpan sebagai draf', kind: BtnKind.outline, onTap: () => save('draf')),
          const SizedBox(height: 10),
          Btn('Terbitkan promo', onTap: () => save('aktif')),
        ]),
      ),
    );
  }
}

/// J24 Kemitraan.
class PartnershipScreen extends StatefulWidget {
  const PartnershipScreen({super.key});
  @override
  State<PartnershipScreen> createState() => _PartnershipScreenState();
}

class _PartnershipScreenState extends State<PartnershipScreen> {
  String f = 'Semua';
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final mine = s.partnerships.where((p) => p.storeId == s.myStore!.id).toList();
    final list = kandidatMitra.where((k) => f == 'Semua' || k.$2 == f).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Kemitraan UMKM')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          Text('Temukan UMKM lain untuk bekerja sama: pemasok bahan, penjahit, atau titip jual.', style: context.tt.bodySmall),
          const SizedBox(height: 12),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [for (final k in ['Semua', 'Pemasok', 'Penjahit', 'Titip jual']) Padding(padding: const EdgeInsets.only(right: 8), child: BkChip(k, selected: f == k, onTap: () => setState(() => f = k)))])),
          const SizedBox(height: 12),
          for (final k in list)
            Builder(builder: (_) {
              final p = mine.where((m) => m.mitra == k.$1).firstOrNull;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CardBox(
                  child: Row(children: [
                    Avatar(nama: k.$1, size: 44),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(k.$1, style: context.tt.titleSmall), Text('${k.$3}  |  ${k.$4}', style: context.tt.labelSmall)])),
                    if (p == null)
                      Btn('Ajak', expand: false, height: 40, onTap: () => guard(context, () => s.invitePartner(k.$1, k.$2), ok: 'Ajakan terkirim ke ${k.$1}'))
                    else
                      Pill(p.status == 'aktif' ? 'AKTIF' : 'MENUNGGU', color: p.status == 'aktif' ? context.bk.green : null, fg: p.status == 'aktif' ? Colors.white : null),
                  ]),
                ),
              );
            }),
          const SectionLabel('Kemitraan aktif'),
          if (mine.isEmpty) Text('Belum ada kemitraan. Ajak satu UMKM di atas untuk memulai.', style: context.tt.bodySmall),
          for (final p in mine)
            MenuRow(
              icon: Icons.handshake_outlined,
              title: p.mitra,
              subtitle: p.status == 'aktif' ? '${p.jenis} · aktif sejak ${tanggalPendek(p.dibuat)}' : '${p.jenis} · menunggu jawaban',
              trailing: p.status == 'aktif' ? null : TextButton(onPressed: () => guard(context, () => s.activatePartner(p), ok: 'Kemitraan dengan ${p.mitra} aktif'), child: const Text('Sudah setuju')),
            ),
        ]),
      ),
    );
  }
}

/// J26 / J26b Ubah profil toko.
class StoreProfileEditScreen extends StatefulWidget {
  const StoreProfileEditScreen({super.key});
  @override
  State<StoreProfileEditScreen> createState() => _StoreProfileEditScreenState();
}

class _StoreProfileEditScreenState extends State<StoreProfileEditScreen> {
  late final st = context.read<AppState>().myStore!;
  late final nama = TextEditingController(text: st.nama);
  late final lokasi = TextEditingController(text: st.lokasi);
  late final desk = TextEditingController(text: st.deskripsi);
  late String avatar = st.avatar;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Ubah Profil Toko')),
        body: Constrained(
          child: ListView(padding: const EdgeInsets.all(20), children: [
            Center(child: Avatar(image: avatar, nama: nama.text, size: 88)),
            const SizedBox(height: 10),
            SizedBox(
              height: 56,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final a in ['avatar_1056_5230', 'avatar_172_759', 'avatar_1056_5231', 'motif_flora', 'kat_kain'])
                  Padding(padding: const EdgeInsets.only(right: 8), child: InkWell(onTap: () => setState(() => avatar = a), child: Avatar(image: a, size: 52))),
              ]),
            ),
            const SizedBox(height: 16),
            Field(label: 'Nama toko', controller: nama, onChanged: (_) => setState(() {})),
            Field(label: 'Lokasi', controller: lokasi),
            Field(label: 'Tentang toko', controller: desk, maxLines: 4),
            Btn('Simpan profil toko', onTap: () async {
              if (nama.text.trim().length < 3) return toast(context, 'Nama toko wajib diisi');
              st
                ..nama = nama.text.trim()
                ..lokasi = lokasi.text.trim()
                ..deskripsi = desk.text.trim()
                ..avatar = avatar;
              await guard(context, () => context.read<AppState>().saveStore(st), ok: 'Profil toko tersimpan');
              if (context.mounted) Navigator.pop(context);
            }),
          ]),
        ),
      );
}
