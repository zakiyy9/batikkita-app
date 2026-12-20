import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Icons;
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/content.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../util/format.dart';
import '../widgets/common.dart';
import 'buyer_home.dart';
import 'cart_checkout.dart';
import 'start.dart';
import '../theme/icons.dart';

/// P12 / P13 Detail produk.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId, this.preview = false});
  final String productId;
  final bool preview; // pratinjau dari sisi penjual (P13b)
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int page = 0;
  String ukuran = '';

  Future<void> act(bool beli) async {
    final s = context.read<AppState>();
    final p = s.productById(widget.productId)!;
    if (p.pakaiUkuran && ukuran.isEmpty) return toast(context, 'Pilih ukuran dulu');
    if (beli) {
      if (!await requireLogin(context, pesan: 'Masuk dulu untuk membeli')) return;
      if (!mounted) return;
    }
    final err = s.addToCart(p, ukuran: ukuran);
    if (err != null) return toast(context, err);
    if (beli) {
      final item = s.cart.firstWhere((c) => c.productId == p.id && c.ukuran == ukuran);
      push(context, CheckoutScreen(items: [item]));
    } else {
      toast(context, 'Ditambahkan ke keranjang${ukuran.isEmpty ? '' : ' · Ukuran $ukuran'}');
      if (s.sisaStok(p, ukuran) <= 0) setState(() => ukuran = '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final p = s.productById(widget.productId);
    if (p == null) return Scaffold(appBar: AppBar(), body: const EmptyState(icon: Icons.inventory_2_outlined, title: 'Produk tidak tersedia'));
    final store = s.storeById(p.storeId);
    final reviews = s.reviewsOf(p.id);
    final sisa = s.sisaStok(p);
    final harga = s.hargaOf(p);
    final fav = s.favorites.contains(p.id);
    final imgs = p.gambar.isEmpty ? [''] : p.gambar;
    final w = MediaQuery.sizeOf(context).width.clamp(0, 560).toDouble();
    return Scaffold(
      body: Constrained(
        child: Stack(children: [
          ListView(padding: EdgeInsets.zero, children: [
            SizedBox(
              height: w * 1.13,
              child: Stack(children: [
                PageView.builder(
                  itemCount: imgs.length,
                  onPageChanged: (v) => setState(() => page = v),
                  itemBuilder: (_, i) => GestureDetector(onTap: () => push(context, PhotoViewer(images: imgs, initial: i)), child: BkImage(imgs[i])),
                ),
                Positioned(
                  right: 20,
                  bottom: 48,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14)),
                    child: Row(children: [
                      for (var i = 0; i < imgs.length; i++)
                        Container(
                          width: i == page ? 9 : 7,
                          height: i == page ? 9 : 7,
                          margin: const EdgeInsets.only(right: 5),
                          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: i == page ? 1 : 0.3)),
                        ),
                      Text('${page + 1} / ${imgs.length}', style: const TextStyle(fontFamily: kFont, fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                    ]),
                  ),
                ),
              ]),
            ),
            Transform.translate(
              offset: const Offset(0, -28),
              child: Container(
                decoration: BoxDecoration(color: c.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.nama, style: context.tt.headlineSmall!.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Row(children: [
                    Text(rupiah(harga), style: context.tt.headlineSmall!.copyWith(fontWeight: FontWeight.w700)),
                    if (harga != p.harga) ...[const SizedBox(width: 8), Text(rupiah(p.harga), style: context.tt.bodySmall!.copyWith(decoration: TextDecoration.lineThrough))],
                    const Spacer(),
                    Pill(stokLabel(sisa), color: sisa <= 0 ? c.red : c.navy),
                  ]),
                  const SizedBox(height: 6),
                  Text(p.meta, style: context.tt.bodySmall),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: () => push(context, AllReviewsScreen(productId: p.id)),
                    child: Row(children: [
                      Icon(Icons.star_rounded, size: 16, color: c.text),
                      const SizedBox(width: 4),
                      Text('${s.ratingOf(p).toStringAsFixed(1).replaceAll('.', ',')}  ·  ${s.ulasanOf(p)} ulasan  ·  ${p.terjual} terjual', style: context.tt.titleSmall!.copyWith(fontSize: 13)),
                    ]),
                  ),
                  if (p.pakaiUkuran) ...[
                    SectionLabel('Pilih ukuran', action: 'Panduan ukuran', onAction: () => showSizeGuide(context)),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final u in ukuranUrut.where(p.stokUkuran.containsKey))
                        BkChip(u, selected: ukuran == u, disabled: s.sisaStok(p, u) <= 0, onTap: () => setState(() => ukuran = ukuran == u ? '' : u)),
                    ]),
                    if (ukuran.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Stok ukuran $ukuran: ${s.sisaStok(p, ukuran)}', style: context.tt.labelSmall)),
                  ],
                  const SizedBox(height: 20),
                  if (store != null)
                    CardBox(
                      onTap: () => push(context, StoreScreen(storeId: store.id)),
                      child: Row(children: [
                        Avatar(image: store.avatar, nama: store.nama),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(store.nama, style: context.tt.titleMedium), Text('${store.lokasi}  |  Lihat toko', style: context.tt.labelSmall)])),
                        Icon(Icons.chevron_right, color: c.text2),
                      ]),
                    ),
                  const SizedBox(height: 16),
                  Text(p.deskripsi, style: context.tt.bodyMedium!.copyWith(color: c.text2)),
                  SectionLabel('Ulasan pembeli', action: reviews.isEmpty ? null : 'Lihat semua', onAction: () => push(context, AllReviewsScreen(productId: p.id))),
                  CardBox(
                    child: Row(children: [
                      Text(s.ratingOf(p).toStringAsFixed(1).replaceAll('.', ','), style: context.tt.displayLarge!.copyWith(fontSize: 48)),
                      const SizedBox(width: 16),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [StarRow(s.ratingOf(p), size: 18), const SizedBox(height: 4), Text('dari ${s.ulasanOf(p)} ulasan · ${p.terjual} terjual', style: context.tt.labelSmall)])),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  for (final r in reviews.take(2)) ReviewTile(r),
                ]),
              ),
            ),
          ]),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            left: 16,
            right: 16,
            child: Row(children: [
              CircleIcon(Icons.arrow_back, filled: true, onTap: () => Navigator.pop(context)),
              const Spacer(),
              if (!widget.preview) ...[
                CircleIcon(Icons.shopping_cart_outlined, filled: true, badge: s.cartCount, onTap: () => push(context, const CartScreen())),
                const SizedBox(width: 8),
                CircleIcon(fav ? Icons.favorite : Icons.favorite_border, filled: true, onTap: () async {
                  if (!await requireLogin(context, pesan: 'Masuk dulu untuk menyimpan favorit')) return;
                  if (!context.mounted) return;
                  final on = await context.read<AppState>().toggleFavorite(p.id);
                  if (context.mounted) toast(context, on ? 'Disimpan ke favorit' : 'Dihapus dari favorit');
                }),
                const SizedBox(width: 8),
              ],
              CircleIcon(Icons.share_outlined, filled: true, onTap: () {
                Clipboard.setData(ClipboardData(text: '${p.nama} · ${rupiah(harga)} di Batik Kita (${store?.nama ?? ''})'));
                toast(context, 'Info produk disalin, tinggal tempel untuk dibagikan');
              }),
            ]),
          ),
          if (!widget.preview)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.bgBottom.withValues(alpha: 0), c.bgBottom, c.bgBottom], stops: const [0, 0.35, 1])),
                padding: EdgeInsets.fromLTRB(24, 24, 24, 12 + MediaQuery.paddingOf(context).bottom),
                child: Row(children: [
                  Expanded(flex: 5, child: Btn('+ Keranjang', kind: BtnKind.outline, onTap: sisa <= 0 ? () => toast(context, 'Stok habis') : () => act(false))),
                  const SizedBox(width: 12),
                  Expanded(flex: 8, child: Btn('Beli sekarang', onTap: sisa <= 0 ? () => toast(context, 'Stok habis') : () => act(true))),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}

class ReviewTile extends StatelessWidget {
  const ReviewTile(this.r, {super.key});
  final Review r;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Avatar(nama: r.nama, size: 36),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(r.nama, style: context.tt.titleSmall), StarRow(r.bintang.toDouble(), size: 13)])),
              Text(r.waktuTeks ?? waktuLalu(r.dibuat), style: context.tt.labelSmall),
            ]),
            if (r.varian.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(r.varian, style: context.tt.labelSmall)),
            if (r.teks.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(r.teks, style: context.tt.bodyMedium)),
          ]),
        ),
      );
}

/// P12u Semua ulasan.
class AllReviewsScreen extends StatelessWidget {
  const AllReviewsScreen({super.key, required this.productId});
  final String productId;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.reviewsOf(productId);
    return Scaffold(
      appBar: AppBar(title: const Text('Semua Ulasan')),
      body: Constrained(
        child: list.isEmpty
            ? const EmptyState(icon: Icons.rate_review_outlined, title: 'Belum ada ulasan')
            : ListView(padding: const EdgeInsets.all(20), children: [for (final r in list) ReviewTile(r)]),
      ),
    );
  }
}

/// Lembar · Panduan ukuran.
void showSizeGuide(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('PANDUAN UKURAN', style: context.tt.displaySmall),
            const SizedBox(height: 4),
            Text('Kemeja, blouse & dress batik · ukuran pakaian (cm)', style: context.tt.bodySmall),
            const SizedBox(height: 14),
            Table(
              border: TableBorder(horizontalInside: BorderSide(color: context.bk.border)),
              children: [
                TableRow(children: [for (final h in ['Ukuran', 'Lingkar dada', 'Panjang', 'Bahu']) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(h, style: context.tt.labelMedium))]),
                for (final r in panduanUkuran)
                  TableRow(children: [for (final v in [r.$1, '${r.$2}', '${r.$3}', '${r.$4}']) Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(v, style: context.tt.titleSmall))]),
              ],
            ),
            const SectionLabel('Cara mengukur', top: 16),
            Text('Bentangkan pakaian yang paling pas di badanmu, lalu ukur lingkar dada dari ketiak ke ketiak (dikali dua), panjang dari bahu ke ujung bawah, dan lebar bahu dari jahitan ke jahitan.', style: context.tt.bodySmall),
            const SizedBox(height: 4),
            Text('*Toleransi jahitan ±1–2 cm.', style: context.tt.labelSmall),
            const SizedBox(height: 16),
            Btn('Mengerti', onTap: () => Navigator.pop(context)),
          ]),
        ),
      ),
    );

/// Lembar · Foto penuh.
class PhotoViewer extends StatelessWidget {
  const PhotoViewer({super.key, required this.images, this.initial = 0});
  final List<String> images;
  final int initial;
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
        body: PageView(
          controller: PageController(initialPage: initial),
          children: [for (final i in images) InteractiveViewer(child: Center(child: BkImage(i, fit: BoxFit.contain)))],
        ),
      );
}

/// P14 Profil toko (dilihat pembeli).
class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, required this.storeId});
  final String storeId;
  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  String tab = 'semua';
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final st = s.storeById(widget.storeId);
    if (st == null) return Scaffold(appBar: AppBar(), body: const EmptyState(icon: Icons.storefront_outlined, title: 'Toko tidak ditemukan'));
    var list = s.productsOf(st.id);
    if (tab == 'favorit') list = list.where((p) => p.favoritToko).toList();
    if (tab == 'terlaris') list = ([...list]..sort((a, b) => b.terjual.compareTo(a.terjual))).take(4).toList();
    final follow = s.followedStores.contains(st.id);
    final own = s.myStore?.id == st.id;
    final cover = s.productsOf(st.id).firstOrNull?.gambar.lastOrNull ?? 'hero';
    return Scaffold(
      body: Constrained(
        maxWidth: 720,
        child: CustomScrollView(slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(background: ColorFiltered(colorFilter: const ColorFilter.mode(Colors.black45, BlendMode.darken), child: BkImage(cover))),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            sliver: SliverList.list(children: [
              Row(children: [
                Avatar(image: st.avatar, nama: st.nama, size: 60),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(st.nama, style: context.tt.titleLarge), Text('${st.lokasi}  |  UMKM batik', style: context.tt.labelSmall)])),
              ]),
              const SizedBox(height: 16),
              if (!own)
                Row(children: [
                  Expanded(
                    child: Btn('Pesan penjual', kind: BtnKind.outline, height: 46, onTap: () async {
                      if (!await requireLogin(context, pesan: 'Masuk dulu untuk mengirim pesan')) return;
                      if (context.mounted) push(context, ChatScreen(storeId: st.id, buyerId: context.read<AppState>().user!.id, asSeller: false));
                    }),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Btn(follow ? 'Mengikuti' : 'Ikuti toko', height: 46, kind: follow ? BtnKind.ghost : BtnKind.primary, onTap: () {
                      context.read<AppState>().toggleFollow(st.id);
                      toast(context, follow ? 'Berhenti mengikuti ${st.nama}' : 'Kamu mengikuti ${st.nama}');
                    }),
                  ),
                ]),
              const SectionLabel('Tentang toko'),
              Text(st.deskripsi, style: context.tt.bodyMedium),
              const SectionLabel('Produk toko'),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final t in [('semua', 'Semua Produk'), ('favorit', 'Etalase Favorit'), ('terlaris', 'Terlaris')])
                    Padding(padding: const EdgeInsets.only(right: 8), child: BkChip(t.$2, selected: tab == t.$1, onTap: () => setState(() => tab = t.$1))),
                ]),
              ),
              const SizedBox(height: 16),
              if (list.isEmpty)
                const EmptyState(icon: Icons.inventory_2_outlined, title: 'Belum ada produk di etalase ini')
              else
                ProductGrid(products: list, onOpen: (p) => openProduct(context, p), onAdd: own ? null : (p) => quickAdd(context, p)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// P14d / P25b Pesan toko (dipakai pembeli & penjual).
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.storeId, required this.buyerId, required this.asSeller, this.orderKode});
  final String storeId;
  final String buyerId;
  final bool asSeller;
  final String? orderKode;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ctl = TextEditingController();
  @override
  void initState() {
    super.initState();
    if (widget.orderKode != null) ctl.text = 'Halo, saya mau tanya soal pesanan #${widget.orderKode}.';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final st = s.storeById(widget.storeId);
    final msgs = s.chatOf(widget.storeId, widget.buyerId);
    final other = widget.asSeller ? (s.orders.where((o) => o.buyerId == widget.buyerId).firstOrNull?.buyerNama ?? 'Pembeli') : (st?.nama ?? 'Penjual');
    final me = widget.asSeller ? 'penjual' : 'pembeli';
    return Scaffold(
      appBar: AppBar(
        title: Column(children: [Text(widget.asSeller ? 'Pesan Pembeli' : 'Pesan Penjual'), Text(other, style: context.tt.labelSmall)]),
        actions: [IconButton(onPressed: s.refresh, icon: const Icon(Icons.refresh))],
      ),
      body: Constrained(
        child: Column(children: [
          Expanded(
            child: msgs.isEmpty
                ? EmptyState(icon: Icons.chat_bubble_outline, title: 'Mulai percakapan', body: widget.asSeller ? 'Balas pertanyaan pembeli di sini.' : 'Tanyakan stok, ukuran, atau pesananmu ke ${st?.nama ?? 'penjual'}.')
                : ListView(padding: const EdgeInsets.all(16), children: [
                    for (final m in msgs)
                      Align(
                        alignment: m.dari == me ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 300),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(color: m.dari == me ? c.navy : c.card2, borderRadius: BorderRadius.circular(16)),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Text(m.isi, style: context.tt.bodyMedium!.copyWith(color: m.dari == me ? c.onNavy : c.text)),
                            Text(jam(m.dibuat), style: context.tt.labelSmall!.copyWith(fontSize: 11, color: m.dari == me ? c.onNavy.withValues(alpha: 0.7) : c.text2)),
                          ]),
                        ),
                      ),
                  ]),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(children: [
                Expanded(child: TextField(controller: ctl, minLines: 1, maxLines: 4, decoration: InputDecoration(hintText: widget.asSeller ? 'Tulis balasan ke pembeli' : 'Tulis pesan ke penjual'))),
                const SizedBox(width: 8),
                Btn('Kirim', expand: false, height: 48, onTap: () {
                  if (ctl.text.trim().isEmpty) return;
                  guard(context, () => context.read<AppState>().sendMessage(widget.storeId, widget.buyerId, me, ctl.text));
                  ctl.clear();
                }),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
