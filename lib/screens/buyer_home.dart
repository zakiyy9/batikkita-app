import 'dart:async';

import 'package:material_ui/material_ui.dart' hide Icons;
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/content.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../util/format.dart';
import '../widgets/common.dart';
import 'account.dart';
import 'cart_checkout.dart';
import 'learn.dart';
import 'orders.dart';
import 'product.dart';
import '../theme/icons.dart';

class BuyerShell extends StatefulWidget {
  const BuyerShell({super.key});
  static final tab = ValueNotifier<int>(0);
  static final shopFilter = ValueNotifier<String>('semua');
  @override
  State<BuyerShell> createState() => _BuyerShellState();
}

class _BuyerShellState extends State<BuyerShell> {
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ValueListenableBuilder<int>(
      valueListenable: BuyerShell.tab,
      builder: (context, i, _) => Scaffold(
        extendBody: true,
        body: IndexedStack(index: i, children: const [HomeTab(), NavPad(ShopTab()), NavPad(CartTab()), NavPad(OrdersTab()), NavPad(AccountTab())]),
        bottomNavigationBar: BkNavBar(
          index: i,
          onTap: (v) => BuyerShell.tab.value = v,
          items: [
            (Icons.home_outlined, 'Beranda', 0),
            (Icons.shopping_bag_outlined, 'Belanja', 0),
            (Icons.shopping_cart_outlined, 'Keranjang', s.cartCount),
            (Icons.inventory_2_outlined, 'Pesanan', s.myOrders.where((o) => o.status == OrderStatus.dikemas || o.status == OrderStatus.dikirim).length),
            (Icons.person_outline, 'Akun', 0),
          ],
        ),
      ),
    );
  }
}

class BkNavBar extends StatelessWidget {
  const BkNavBar({super.key, required this.index, required this.onTap, required this.items});
  final int index;
  final ValueChanged<int> onTap;
  final List<(IconData, String, int)> items;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final hl = c.isDark ? const Color(0x24FFFFFF) : const Color(0x14000000);
    final hlBorder = c.isDark ? const Color(0x38FFFFFF) : const Color(0x1F000000);
    final safe = MediaQuery.of(context).viewPadding.bottom;
    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, safe > 30 ? safe - 18 : 12),
        child: Constrained(
          child: DecoratedBox(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(31), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: c.isDark ? 0.35 : 0.08), blurRadius: 30, offset: const Offset(0, 10))]),
            child: Glass(
              radius: 31,
              child: SizedBox(
                height: 62,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Row(children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onTap(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            decoration: BoxDecoration(color: i == index ? hl : Colors.transparent, borderRadius: BorderRadius.circular(27), border: Border.all(color: i == index ? hlBorder : Colors.transparent)),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Badge(
                                isLabelVisible: items[i].$3 > 0,
                                label: Text('${items[i].$3}'),
                                backgroundColor: c.red,
                                child: Icon(items[i].$1, size: 22, color: i == index ? c.text : c.text2),
                              ),
                              const SizedBox(height: 4),
                              Text(items[i].$2, maxLines: 1, overflow: TextOverflow.clip, style: TextStyle(fontFamily: kFont, fontSize: 11, letterSpacing: -0.1, fontWeight: i == index ? FontWeight.w600 : FontWeight.w500, color: i == index ? c.text : c.text2)),
                            ]),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ruang bawah agar isi bisa digulir melewati navigasi kaca.
const kNavSpace = 110.0;

/// Memberi jarak bawah setinggi navigasi kaca untuk tab yang tidak menggulir di bawahnya.
class NavPad extends StatelessWidget {
  const NavPad(this.child, {super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final b = MediaQuery.of(context).viewPadding.bottom;
    return Padding(padding: EdgeInsets.only(bottom: 62 + (b > 30 ? b - 18 : 12)), child: MediaQuery.removePadding(context: context, removeBottom: true, child: child));
  }
}

void openProduct(BuildContext context, Product p) => push(context, ProductDetailScreen(productId: p.id));

/// Tombol "+" cepat: pakaian membuka detail untuk memilih ukuran.
void quickAdd(BuildContext context, Product p) {
  if (p.pakaiUkuran) {
    openProduct(context, p);
    return;
  }
  final err = context.read<AppState>().addToCart(p);
  toast(context, err ?? 'Ditambahkan ke keranjang');
}

class CircleIcon extends StatelessWidget {
  const CircleIcon(this.icon, {super.key, required this.onTap, this.badge = 0, this.filled = false});
  final IconData icon;
  final VoidCallback onTap;
  final int badge;
  final bool filled;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return GestureDetector(
      onTap: onTap,
      child: Stack(clipBehavior: Clip.none, children: [
        Glass(
          radius: 22,
          color: filled ? Colors.black.withValues(alpha: 0.55) : null,
          borderColor: filled ? Colors.white24 : null,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 22, color: filled ? const Color(0xFFF2F1EC) : c.text)),
        ),
        if (badge > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18),
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(9)),
              child: Text('$badge', style: TextStyle(fontFamily: kFont, fontSize: 11, fontWeight: FontWeight.w700, color: c.onPrimary)),
            ),
          ),
      ]),
    );
  }
}

/// Logo kelopak Batik Kita (4 lingkaran + inti), sesuai Figma.
class BkLogo extends StatelessWidget {
  const BkLogo({super.key, this.size = 24});
  final double size;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final u = size / 24;
    Widget dot(double l, double t, double d, Color col) => Positioned(left: l * u, top: t * u, child: Container(width: d * u, height: d * u, decoration: BoxDecoration(color: col, shape: BoxShape.circle)));
    return SizedBox(width: size, height: size, child: Stack(children: [
      dot(6, 0, 12, c.text), dot(12, 6, 12, c.text), dot(6, 12, 12, c.text), dot(0, 6, 12, c.text), dot(8.5, 8.5, 7, c.isDark ? const Color(0xFF090909) : Colors.white),
    ]));
  }
}

/// P04 Beranda.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final cat = s.catalog;
    final terlaris = [...cat]..sort((a, b) => b.terjual.compareTo(a.terjual));
    final baru = [...cat]..sort((a, b) => b.dibuat.compareTo(a.dibuat));
    final kats = [('Kain', 'kain', 'kat_kain'), ('Pakaian', 'pakaian', 'kat_pakaian'), ('Aksesori', 'aksesori', 'kat_aksesori'), ('Sekitar', 'sekitar', 'kat_sekitar')];
    final motif = [('Flora', 'motif_flora'), ('Kawung', 'sarung_bantal_kawung_1'), ('Aksara', 'kemeja_batik_aksara_2'), ('Isen-isen', 'kain_madura_bunga_putih_1')];
    final unggulan = cat.where((p) => p.nama.contains('Biru Flora')).firstOrNull ?? cat.firstOrNull;
    final rekomendasi = cat.where((p) => !terlaris.take(4).contains(p)).toList();
    void goShop(String f) {
      BuyerShell.shopFilter.value = f;
      BuyerShell.tab.value = 1;
    }

    const white = Color(0xFFF2F1EC);
    const soft = Color(0xFFCFCFCF);
    return RefreshIndicator(
      onRefresh: s.refresh,
      child: Constrained(
        maxWidth: 720,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 2, 24, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Transform.translate(
                      offset: const Offset(-10, 0),
                      child: Glass(
                        radius: 22,
                        child: SizedBox(
                          height: 44,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(10, 0, 16, 0),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const BkLogo(),
                              const SizedBox(width: 10),
                              Text('BATIK KITA', style: TextStyle(fontFamily: kFont, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 3.5, color: c.text)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    CircleIcon(Icons.notifications_none, badge: s.unreadCount, onTap: () => push(context, const NotificationsScreen())),
                    const SizedBox(width: 12),
                    CircleIcon(Icons.shopping_cart_outlined, badge: s.cartCount, onTap: () => BuyerShell.tab.value = 2),
                  ]),
                  const SizedBox(height: 12),
                  Text(s.user == null ? 'Selamat datang' : 'Halo, ${s.user!.nama.split(' ').first}', style: TextStyle(fontFamily: kFont, fontSize: 14, color: c.text2)),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => push(context, const SearchScreen()),
                    child: Glass(
                      radius: 24,
                      child: SizedBox(
                        height: 48,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(children: [Icon(Icons.search, size: 22, color: c.text), const SizedBox(width: 10), Text('Cari kain, kemeja, atau motif', style: TextStyle(fontFamily: kFont, fontSize: 14, color: c.hint))]),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Hero 342x460
                  GestureDetector(
                    onTap: () => goShop('kain'),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: SizedBox(
                        height: 460,
                        child: Stack(fit: StackFit.expand, children: [
                          const BkImage('hero'),
                          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x0D090909), Color(0x59090909), Color(0xF2090909)], stops: [0, 0.45, 1]))),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
                              const Text('KOLEKSI MADURA 2026', style: TextStyle(fontFamily: kFont, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 2.2, color: soft)),
                              const SizedBox(height: 8),
                              const Text('BATIK TULIS,\nDIBUAT TANGAN.', style: TextStyle(fontFamily: kDisplay, fontSize: 40, height: 1.04, color: white)),
                              const SizedBox(height: 8),
                              const SizedBox(width: 290, child: Text('Kain dan pakaian langsung dari pengrajin.', style: TextStyle(fontFamily: kFont, fontSize: 14, height: 1.2, color: soft))),
                              const SizedBox(height: 32),
                              Container(
                                height: 44,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                                decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(14)),
                                child: const Text('BELANJA KOLEKSI', style: TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700, letterSpacing: 1.2, fontSize: 14, color: Color(0xFF090909))),
                              ),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  ),
                  const _Label('Kategori'),
                  Row(children: [
                    for (final (i, k) in kats.indexed) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => k.$2 == 'sekitar' ? push(context, const NearbyScreen()) : goShop(k.$2),
                          child: Column(children: [
                            AspectRatio(aspectRatio: 1, child: BkImage(k.$3, radius: 18)),
                            const SizedBox(height: 8),
                            Text(k.$1, style: TextStyle(fontFamily: kFont, fontSize: 13, fontWeight: FontWeight.w600, color: c.text)),
                          ]),
                        ),
                      ),
                    ],
                  ]),
                  _Label('Koleksi terbaru', action: 'Lihat semua', onAction: () => goShop('semua')),
                ]),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _HScroll(products: baru.take(6).toList())),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverList.list(children: [
              const SizedBox(height: 36),
              const _PromoPager(),
              const _Label('Pilihan motif', top: 20),
              Row(children: [
                for (final (i, m) in motif.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => push(context, const SearchScreen()),
                      child: Column(children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.border)),
                          child: ClipOval(child: BkImage(m.$2)),
                        ),
                        const SizedBox(height: 8),
                        Text(m.$1, style: TextStyle(fontFamily: kFont, fontSize: 13, color: c.text)),
                      ]),
                    ),
                  ),
                ],
              ]),
              const _Label('Toko di BatikKita', top: 32),
            ]),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 24), children: [
                for (final st in s.stores)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => push(context, StoreScreen(storeId: st.id)),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(5, 5, 16, 5),
                        decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: c.borderStrong)),
                        child: Row(children: [
                          Avatar(image: st.avatar, nama: st.nama, size: 34),
                          const SizedBox(width: 8),
                          Text(st.nama, style: TextStyle(fontFamily: kFont, fontSize: 13, fontWeight: FontWeight.w600, color: c.text)),
                        ]),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverList.list(children: [
              _Label('Terlaris', action: 'Lihat semua', onAction: () => goShop('semua'), top: 24),
              ProductGrid(products: terlaris.take(4).toList(), onOpen: (p) => openProduct(context, p), onAdd: (p) => quickAdd(context, p)),
              if (unggulan != null) ...[
                const _Label('Produk unggulan', top: 36),
                GestureDetector(
                  onTap: () => openProduct(context, unggulan),
                  child: Container(
                    height: 220,
                    decoration: BoxDecoration(color: c.isDark ? const Color(0xFF1B1B1B) : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: c.border)),
                    clipBehavior: Clip.antiAlias,
                    child: Row(children: [
                      SizedBox(width: 150, child: BkImage(unggulan.gambarUtama, radius: 20)),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('UNGGULAN PEKAN INI', style: TextStyle(fontFamily: kFont, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.2, color: c.isDark ? const Color(0xFF8FA6BF) : c.navy)),
                            const SizedBox(height: 6),
                            Text(unggulan.nama, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kFont, fontSize: 17, height: 1.2, fontWeight: FontWeight.w600, color: c.text)),
                            const SizedBox(height: 6),
                            Text('${unggulan.kategoriLabel}  ·  ${unggulan.meta.split('·').last.trim()}', style: TextStyle(fontFamily: kFont, fontSize: 12, color: c.text2)),
                            const Spacer(),
                            Text(rupiah(s.hargaOf(unggulan)), style: TextStyle(fontFamily: kFont, fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
                            const SizedBox(height: 10),
                            Container(
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: c.isDark ? const Color(0xFF5A5A5A) : c.borderStrong)),
                              child: Text('LIHAT PRODUK', style: TextStyle(fontFamily: kFont, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: c.text)),
                            ),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                ),
              ],
              const _Label('Rekomendasi untukmu', top: 36),
            ]),
          ),
          SliverToBoxAdapter(child: _HScroll(products: rekomendasi.take(6).toList())),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 36, 24, kNavSpace),
            sliver: SliverToBoxAdapter(
              child: GestureDetector(
                onTap: () => push(context, const LearnScreen()),
                child: Container(
                  height: 84,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: c.border)),
                  child: Row(children: [
                    Icon(Icons.school_outlined, color: c.text),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Belajar dan komunitas', style: TextStyle(fontFamily: kFont, fontSize: 15, fontWeight: FontWeight.w600, color: c.text)),
                        const SizedBox(height: 4),
                        Text('Artikel, pelatihan, modal & forum', style: TextStyle(fontFamily: kFont, fontSize: 12, color: c.text2)),
                      ]),
                    ),
                    Icon(Icons.chevron_right, color: c.text),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.action, this.onAction, this.top = 32});
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final double top;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 12),
      child: Row(children: [
        Expanded(child: Text(text.toUpperCase(), style: TextStyle(fontFamily: kFont, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.5, color: c.text2))),
        if (action != null) GestureDetector(onTap: onAction, child: Text(action!, style: TextStyle(fontFamily: kFont, fontSize: 13, fontWeight: FontWeight.w600, color: c.text))),
      ]),
    );
  }
}

/// Deretan kartu produk yang digeser ke samping (164 x 316).
class _HScroll extends StatelessWidget {
  const _HScroll({required this.products});
  final List<Product> products;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 316,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: products.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (context, i) => SizedBox(width: 164, child: ProductCard(product: products[i], onTap: () => openProduct(context, products[i]), onAdd: () => quickAdd(context, products[i]))),
        ),
      );
}

/// Banner promo yang bisa digeser + titik penanda (titik aktif putih).
class _PromoPager extends StatefulWidget {
  const _PromoPager();
  @override
  State<_PromoPager> createState() => _PromoPagerState();
}

class _PromoPagerState extends State<_PromoPager> {
  static const n = 3;
  static const start = n * 1000; // halaman "tak terbatas" agar dari slide 3 lanjut maju ke slide 1
  final ctl = PageController(initialPage: start);
  int i = 0;
  Timer? timer;

  /// Sesuai Figma: geser otomatis tiap 4 detik, animasi 0,4 detik ease-in-out.
  void _schedule() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !ctl.hasClients) return;
      ctl.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    });
  }

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void dispose() {
    timer?.cancel();
    ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final slides = [
      _PromoCard(img: 'promo1', tag: 'EKSKLUSIF DI BATIKKITA', title: 'POTONGAN 10%\nKAIN TULIS MADURA', sub: 'Sampai 31 Des 2026  ·  kode KITA10', cta: 'Lihat kain  →', onTap: () {
        BuyerShell.shopFilter.value = 'kain';
        BuyerShell.tab.value = 1;
      }),
      _PromoCard(img: 'unggulan', tag: 'KHUSUS PEMBELI SEKITAR', title: 'GRATIS ONGKIR\nDARI UMKM SEKITAR', sub: 'Kupon di Konfirmasi Pesanan', cta: 'Lihat toko sekitar  →', onTap: () => push(context, const NearbyScreen())),
      _PromoCard(img: 'promo2', tag: 'GRATIS UNTUK SEMUA', title: 'KENALI MOTIF\nSEBELUM MEMBELI', sub: 'Artikel dan forum gratis', cta: 'Mulai belajar  →', onTap: () => push(context, const LearnScreen())),
    ];
    return Column(children: [
      SizedBox(
        height: 188,
        child: NotificationListener<ScrollStartNotification>(
          // Saat digeser manual, hitung ulang 4 detik dari awal.
          onNotification: (e) {
            if (e.dragDetails != null) _schedule();
            return false;
          },
          child: PageView.builder(
            controller: ctl,
            onPageChanged: (v) => setState(() => i = v % n),
            itemBuilder: (_, v) => slides[v % n],
          ),
        ),
      ),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var d = 0; d < slides.length; d++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: 7,
            height: 7,
            decoration: BoxDecoration(shape: BoxShape.circle, color: d == i ? c.text : const Color(0xFF737373).withValues(alpha: 0.7)),
          ),
      ]),
    ]);
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.img, required this.tag, required this.title, required this.sub, required this.cta, required this.onTap});
  final String img;
  final String tag;
  final String title;
  final String sub;
  final String cta;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(fit: StackFit.expand, children: [
            BkImage(img),
            const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xF2090909), Color(0x59090909), Color(0x1A090909)], stops: [0, 0.75, 1]))),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFF24364B), borderRadius: BorderRadius.circular(10)),
                  child: Text(tag, style: const TextStyle(fontFamily: kFont, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1, color: Color(0xFFF2F1EC))),
                ),
                const SizedBox(height: 8),
                Text(title, style: const TextStyle(fontFamily: kDisplay, fontSize: 26, height: 1.08, color: Color(0xFFF2F1EC))),
                const Spacer(),
                Text(sub, style: const TextStyle(fontFamily: kFont, fontSize: 12, color: Color(0xFFCFCFCF))),
                const SizedBox(height: 12),
                Text(cta, style: const TextStyle(fontFamily: kFont, fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFF2F1EC))),
              ]),
            ),
          ]),
        ),
      );
}

/// P07–P10 Belanja (semua / kain / pakaian / aksesori).
class ShopTab extends StatefulWidget {
  const ShopTab({super.key});
  @override
  State<ShopTab> createState() => _ShopTabState();
}

class _ShopTabState extends State<ShopTab> {
  String sort = 'populer';
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return SafeArea(
      bottom: false,
      child: ValueListenableBuilder<String>(
        valueListenable: BuyerShell.shopFilter,
        builder: (context, f, _) {
          var list = s.catalog.where((p) => f == 'semua' || p.kategori == f).toList();
          switch (sort) {
            case 'murah':
              list.sort((a, b) => s.hargaOf(a).compareTo(s.hargaOf(b)));
            case 'mahal':
              list.sort((a, b) => s.hargaOf(b).compareTo(s.hargaOf(a)));
            case 'rating':
              list.sort((a, b) => s.ratingOf(b).compareTo(s.ratingOf(a)));
            default:
              list.sort((a, b) => b.terjual.compareTo(a.terjual));
          }
          return RefreshIndicator(
            onRefresh: s.refresh,
            child: Constrained(
              maxWidth: 720,
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
                Row(children: [
                  const Expanded(child: PageTitle('Belanja')),
                  CircleIcon(Icons.search, onTap: () => push(context, const SearchScreen())),
                  const SizedBox(width: 10),
                  CircleIcon(Icons.sort, onTap: () async {
                    final v = await showModalBottomSheet<String>(
                      context: context,
                      builder: (_) => SafeArea(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const SizedBox(height: 12),
                          for (final o in [('populer', 'Terlaris'), ('rating', 'Rating tertinggi'), ('murah', 'Harga terendah'), ('mahal', 'Harga tertinggi')])
                            ListTile(title: Text(o.$2), trailing: sort == o.$1 ? const Icon(Icons.check) : null, onTap: () => Navigator.pop(context, o.$1)),
                        ]),
                      ),
                    );
                    if (v != null) setState(() => sort = v);
                  }),
                ]),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final k in [('semua', 'Semua'), ('kain', 'Kain'), ('pakaian', 'Pakaian'), ('aksesori', 'Aksesori')])
                      Padding(padding: const EdgeInsets.only(right: 8), child: BkChip(k.$2, selected: f == k.$1, onTap: () => BuyerShell.shopFilter.value = k.$1)),
                    BkChip('Sekitar', icon: Icons.near_me_outlined, onTap: () => push(context, const NearbyScreen())),
                  ]),
                ),
                const SizedBox(height: 6),
                Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('${list.length} produk', style: context.tt.labelSmall)),
                if (list.isEmpty) const EmptyState(icon: Icons.inventory_2_outlined, title: 'Belum ada produk') else ProductGrid(products: list, onOpen: (p) => openProduct(context, p), onAdd: (p) => quickAdd(context, p)),
              ]),
            ),
          );
        },
      ),
    );
  }
}

/// P05 Cari + P06 Hasil cari.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initial = ''});
  final String initial;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final q = TextEditingController(text: widget.initial);
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final res = s.search(q.text);
    final stores = q.text.trim().isEmpty ? <Store>[] : s.stores.where((x) => x.nama.toLowerCase().contains(q.text.trim().toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: q,
            autofocus: widget.initial.isEmpty,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            style: context.tt.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Cari kain, kemeja, motif',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: q.text.isEmpty ? null : IconButton(icon: const Icon(Icons.close), onPressed: () => setState(q.clear)),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ),
      body: Constrained(
        maxWidth: 720,
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          if (q.text.trim().isEmpty) ...[
            const SectionLabel('Pencarian populer', top: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [for (final t in pencarianPopuler) BkChip(t, onTap: () => setState(() => q.text = t))]),
            const SectionLabel('Toko di BatikKita'),
            for (final st in s.stores)
              MenuRow(icon: Icons.storefront_outlined, title: st.nama, subtitle: st.lokasi, onTap: () => push(context, StoreScreen(storeId: st.id))),
            const SectionLabel('Cari berdasarkan motif'),
            for (final m in motifCari) MenuRow(icon: Icons.texture, title: m.$1, subtitle: m.$2, onTap: () => setState(() => q.text = m.$3)),
          ] else ...[
            for (final st in stores) MenuRow(icon: Icons.storefront_outlined, title: st.nama, subtitle: st.lokasi, onTap: () => push(context, StoreScreen(storeId: st.id))),
            Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('${res.length} produk untuk "${q.text.trim()}"', style: context.tt.labelSmall)),
            if (res.isEmpty)
              const EmptyState(icon: Icons.search_off, title: 'Produk tidak ditemukan', body: 'Coba kata lain, misalnya kemeja, kain, navy, kawung, atau nama toko.')
            else
              ProductGrid(products: res, onOpen: (p) => openProduct(context, p), onAdd: (p) => quickAdd(context, p)),
          ],
        ]),
      ),
    );
  }
}

/// P11 Produk sekitar.
class NearbyScreen extends StatelessWidget {
  const NearbyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final stores = [...s.stores]..sort((a, b) => a.jarakKm.compareTo(b.jarakKm));
    final promoProducts = s.catalog.where((p) => s.promoOf(p) != null || s.gratisOngkirToko(p.storeId)).toList();
    final a = s.mainAddress;
    return Scaffold(
      appBar: AppBar(title: const Text('Produk Sekitar')),
      body: Constrained(
        maxWidth: 720,
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          CardBox(
            child: Row(children: [
              const Icon(Icons.place_outlined),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Dikirim ke', style: context.tt.labelSmall), Text(a == null ? 'Belum ada alamat' : a.ringkas, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall)])),
              TextButton(onPressed: () => push(context, const AddressesScreen()), child: const Text('Ubah')),
            ]),
          ),
          const SectionLabel('UMKM batik terdekat'),
          for (final st in stores)
            MenuRow(
              icon: Icons.storefront_outlined,
              title: st.nama,
              subtitle: '${st.lokasi} · ${st.jarakKm.toStringAsFixed(1).replaceAll('.', ',')} km',
              trailing: s.gratisOngkirToko(st.id)
                  ? const Pill('GRATIS ONGKIR')
                  : (s.promos.any((p) => p.berlaku() && p.storeId == st.id) ? Pill(s.promos.firstWhere((p) => p.berlaku() && p.storeId == st.id).label) : null),
              onTap: () => push(context, StoreScreen(storeId: st.id)),
            ),
          const SectionLabel('Promo di sekitar Anda'),
          if (promoProducts.isEmpty)
            Text('Belum ada promo aktif. Penjual bisa membuat promo dari menu Promo.', style: context.tt.bodySmall)
          else
            ProductGrid(products: promoProducts, onOpen: (p) => openProduct(context, p), onAdd: (p) => quickAdd(context, p)),
          const SizedBox(height: 16),
          Text('Belanja dari UMKM terdekat membuat ongkos kirim lebih ringan.', style: context.tt.bodySmall),
        ]),
      ),
    );
  }
}

/// P04n Notifikasi.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AppState>().markAllRead());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.notifications;
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: Constrained(
        child: list.isEmpty
            ? EmptyState(
                icon: Icons.notifications_none,
                title: s.user == null ? 'Masuk untuk melihat notifikasi' : 'Belum ada notifikasi',
                body: 'Kabar pesanan, pembayaran, dan pelatihan akan muncul di sini.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final n = list[i];
                  return CardBox(
                    onTap: () {
                      if (n.tujuan.startsWith('pesanan:')) {
                        push(context, OrderDetailScreen(orderId: n.tujuan.substring(8)));
                      }
                    },
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(width: 40, height: 40, decoration: BoxDecoration(color: context.bk.navy, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.notifications_none, color: Colors.white, size: 20)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [Expanded(child: Text(n.judul, style: context.tt.titleSmall)), Text(waktuLalu(n.dibuat), style: context.tt.labelSmall)]),
                          const SizedBox(height: 4),
                          Text(n.isi, style: context.tt.bodySmall),
                        ]),
                      ),
                    ]),
                  );
                },
              ),
      ),
    );
  }
}
