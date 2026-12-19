import 'package:material_ui/material_ui.dart';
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
        body: IndexedStack(index: i, children: const [HomeTab(), ShopTab(), CartTab(), OrdersTab(), AccountTab()]),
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
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: Constrained(
          child: Container(
            height: 66,
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(33), border: Border.all(color: c.border)),
            padding: const EdgeInsets.all(5),
            child: Row(children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: () => onTap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(color: i == index ? c.card2 : Colors.transparent, borderRadius: BorderRadius.circular(28), border: Border.all(color: i == index ? c.borderStrong : Colors.transparent)),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Badge(
                          isLabelVisible: items[i].$3 > 0,
                          label: Text('${items[i].$3}'),
                          backgroundColor: c.red,
                          child: Icon(items[i].$1, size: 22, color: i == index ? c.text : c.text2),
                        ),
                        const SizedBox(height: 2),
                        Text(items[i].$2, maxLines: 1, overflow: TextOverflow.clip, style: TextStyle(fontFamily: kFont, fontSize: 11, fontWeight: i == index ? FontWeight.w700 : FontWeight.w500, color: i == index ? c.text : c.text2)),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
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
    return Material(
      color: filled ? Colors.black.withValues(alpha: 0.55) : c.card2,
      shape: CircleBorder(side: BorderSide(color: filled ? Colors.transparent : c.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Badge(isLabelVisible: badge > 0, label: Text('$badge'), backgroundColor: c.red, child: Icon(icon, size: 22, color: filled ? Colors.white : c.text)),
        ),
      ),
    );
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
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: s.refresh,
        child: Constrained(
          maxWidth: 720,
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: c.card2, borderRadius: BorderRadius.circular(24), border: Border.all(color: c.border)),
                child: Row(children: [
                  Icon(Icons.local_florist_outlined, size: 18, color: c.text),
                  const SizedBox(width: 8),
                  Text('BATIK KITA', style: context.tt.labelLarge!.copyWith(letterSpacing: 3, fontSize: 13)),
                ]),
              ),
              const Spacer(),
              CircleIcon(Icons.notifications_none, badge: s.unreadCount, onTap: () => push(context, const NotificationsScreen())),
              const SizedBox(width: 10),
              CircleIcon(Icons.shopping_cart_outlined, badge: s.cartCount, onTap: () => BuyerShell.tab.value = 2),
            ]),
            const SizedBox(height: 14),
            Text(s.user == null ? 'Selamat datang' : 'Halo, ${s.user!.nama.split(' ').first}', style: context.tt.bodySmall),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => push(context, const SearchScreen()),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: c.card2, borderRadius: BorderRadius.circular(24), border: Border.all(color: c.border)),
                child: Row(children: [Icon(Icons.search, color: c.text2), const SizedBox(width: 10), Text('Cari kain, kemeja, atau motif', style: context.tt.bodySmall)]),
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: 360,
                child: Stack(fit: StackFit.expand, children: [
                  const BkImage('hero'),
                  const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black87]))),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
                      const Text('KOLEKSI MADURA 2026', style: TextStyle(fontFamily: kFont, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2, color: Colors.white)),
                      const SizedBox(height: 6),
                      const Text('BATIK TULIS,\nDIBUAT TANGAN.', style: TextStyle(fontFamily: kDisplay, fontSize: 34, height: 1.05, color: Colors.white)),
                      const SizedBox(height: 6),
                      const Text('Kain dan pakaian langsung dari pengrajin.', style: TextStyle(fontFamily: kFont, fontSize: 13, color: Colors.white)),
                      const SizedBox(height: 14),
                      Material(
                        color: const Color(0xFFF2F1EC),
                        shape: const StadiumBorder(),
                        child: InkWell(
                          customBorder: const StadiumBorder(),
                          onTap: () {
                            BuyerShell.shopFilter.value = 'kain';
                            BuyerShell.tab.value = 1;
                          },
                          child: const Padding(padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12), child: Text('BELANJA KOLEKSI', style: TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700, letterSpacing: 1.2, fontSize: 13, color: Color(0xFF090909)))),
                        ),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
            const SectionLabel('Kategori'),
            Row(children: [
              for (final k in kats)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      if (k.$2 == 'sekitar') {
                        push(context, const NearbyScreen());
                      } else {
                        BuyerShell.shopFilter.value = k.$2;
                        BuyerShell.tab.value = 1;
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(children: [AspectRatio(aspectRatio: 1, child: BkImage(k.$3, radius: 16)), const SizedBox(height: 6), Text(k.$1, style: context.tt.labelSmall!.copyWith(color: c.text))]),
                    ),
                  ),
                ),
            ]),
            SectionLabel('Terlaris', action: 'Lihat semua', onAction: () {
              BuyerShell.shopFilter.value = 'semua';
              BuyerShell.tab.value = 1;
            }),
            ProductGrid(products: terlaris.take(4).toList(), onOpen: (p) => openProduct(context, p), onAdd: (p) => quickAdd(context, p)),
            const SectionLabel('Promo'),
            SizedBox(
              height: 170,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                _PromoCard(img: 'promo1', title: 'POTONGAN Rp25.000 UNTUK PESANANMU', sub: 'Pakai kupon di Konfirmasi Pesanan', onTap: () => BuyerShell.tab.value = 1),
                _PromoCard(img: 'unggulan', title: 'GRATIS ONGKIR DARI UMKM SEKITAR', sub: 'Lihat toko sekitar →', onTap: () => push(context, const NearbyScreen())),
                _PromoCard(img: 'promo2', title: 'KENALI MOTIF SEBELUM MEMBELI', sub: 'Artikel dan forum gratis', onTap: () => push(context, const LearnScreen())),
              ]),
            ),
            const SectionLabel('Produk terbaru'),
            ProductGrid(products: baru.take(6).toList(), onOpen: (p) => openProduct(context, p), onAdd: (p) => quickAdd(context, p)),
            const SizedBox(height: 16),
            MenuRow(icon: Icons.school_outlined, title: 'Belajar & komunitas', subtitle: 'Artikel, pelatihan, modal & forum', onTap: () => push(context, const LearnScreen())),
          ]),
        ),
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.img, required this.title, required this.sub, required this.onTap});
  final String img;
  final String title;
  final String sub;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            width: 300,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(fit: StackFit.expand, children: [
                BkImage(img),
                const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black87, Colors.transparent]))),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
                    SizedBox(width: 200, child: Text(title, style: const TextStyle(fontFamily: kDisplay, fontSize: 22, height: 1.1, color: Colors.white))),
                    const SizedBox(height: 6),
                    Text(sub, style: const TextStyle(fontFamily: kFont, fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                  ]),
                ),
              ]),
            ),
          ),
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
