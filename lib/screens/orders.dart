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
import 'product.dart';
import 'start.dart';
import '../theme/icons.dart';

String statusLabel(String s) => switch (s) {
      OrderStatus.menungguBayar => 'Menunggu pembayaran',
      OrderStatus.dikemas => 'Menunggu dikemas penjual',
      OrderStatus.dikirim => 'Sedang dikirim kurir',
      OrderStatus.selesai => 'Pesanan selesai',
      _ => 'Dibatalkan',
    };

String ringkasItems(AppState s, Order o) {
  final it = s.itemsOf(o.id);
  if (it.isEmpty) return '';
  final first = it.first.nama + (it.first.ukuran.isEmpty ? '' : ' (${it.first.ukuran})');
  return it.length > 1 ? '$first + ${it.length - 1} barang' : first;
}

/// P24 Pesanan saya.
class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});
  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    if (s.user == null) {
      return SafeArea(
        child: EmptyState(icon: Icons.inventory_2_outlined, title: 'Masuk untuk melihat pesanan', body: 'Status, lacak pengiriman, dan ulasan ada di sini.', action: 'Masuk', onAction: () => push(context, const LoginScreen(popOnly: true))),
      );
    }
    final groups = [
      s.myOrders.where((o) => o.status == OrderStatus.menungguBayar || o.status == OrderStatus.dikemas).toList(),
      s.myOrders.where((o) => o.status == OrderStatus.dikirim).toList(),
      s.myOrders.where((o) => o.status == OrderStatus.selesai || o.status == OrderStatus.batal).toList(),
    ];
    final list = groups[tab];
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: s.refresh,
        child: Constrained(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
            const PageTitle('Pesanan Saya'),
            const SizedBox(height: 14),
            Row(children: [
              for (final (i, t) in ['Dikemas', 'Dikirim', 'Selesai'].indexed)
                Padding(padding: const EdgeInsets.only(right: 8), child: BkChip('$t${groups[i].isEmpty ? '' : ' (${groups[i].length})'}', selected: tab == i, onTap: () => setState(() => tab = i))),
            ]),
            const SizedBox(height: 16),
            if (list.isEmpty)
              EmptyState(icon: Icons.inventory_2_outlined, title: 'Belum ada pesanan', body: 'Pesanan akan muncul di sini setelah kamu menyelesaikan pembayaran.', action: 'Mulai belanja', onAction: () => BuyerShell.tab.value = 1)
            else
              for (final o in list) OrderCard(order: o),
          ]),
        ),
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, this.seller = false, this.onTap});
  final Order order;
  final bool seller;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final o = order;
    final items = s.itemsOf(o.id);
    final n = items.fold<int>(0, (a, i) => a + i.jumlah);
    final tiba = s.paketTiba(o);
    final label = switch (o.status) {
      OrderStatus.menungguBayar => 'BELUM BAYAR',
      OrderStatus.dikemas => seller ? 'PERLU DIKEMAS' : 'DIKEMAS',
      OrderStatus.dikirim => tiba ? 'TIBA' : 'DIKIRIM',
      OrderStatus.selesai => 'SELESAI',
      _ => 'BATAL',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CardBox(
        onTap: onTap ?? () => push(context, OrderDetailScreen(orderId: o.id)),
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            BkImage(items.firstOrNull?.gambar ?? '', width: 72, height: 72, radius: 12),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('#${o.kode}', style: context.tt.titleSmall),
                const SizedBox(height: 2),
                Text(ringkasItems(s, o), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.bodySmall),
                const SizedBox(height: 2),
                Text('$n barang  |  ${rupiah(o.total)}', style: context.tt.labelSmall),
                Text(seller ? o.buyerNama : (s.storeById(o.storeId)?.nama ?? ''), style: context.tt.labelSmall),
              ]),
            ),
            Pill(label, color: o.status == OrderStatus.selesai ? c.green : (o.status == OrderStatus.batal || o.status == OrderStatus.menungguBayar ? c.red : c.navy), fg: Colors.white),
          ]),
          if (!seller && o.status == OrderStatus.dikirim && tiba) ...[
            const SizedBox(height: 10),
            Btn('Pesanan sudah diterima', height: 44, onTap: () => _receive(context, o)),
          ],
          if (!seller && o.status == OrderStatus.selesai && items.any((i) => !i.diulas)) ...[
            const SizedBox(height: 10),
            Btn('Beri ulasan', kind: BtnKind.outline, height: 44, onTap: () => push(context, ReviewScreen(orderId: o.id))),
          ],
        ]),
      ),
    );
  }
}

Future<void> _receive(BuildContext context, Order o) async {
  await guard(context, () => context.read<AppState>().completeOrder(o));
  if (context.mounted) push(context, ReceivedScreen(orderId: o.id));
}

/// P25 Detail pesanan.
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final String orderId;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final o = s.orders.where((x) => x.id == orderId).firstOrNull;
    if (o == null) return Scaffold(appBar: AppBar(), body: const EmptyState(icon: Icons.inventory_2_outlined, title: 'Pesanan tidak ditemukan'));
    final items = s.itemsOf(o.id);
    final st = s.storeById(o.storeId);
    final tiba = s.paketTiba(o);
    final steps = ['Dibayar', 'Dikemas', 'Dikirim', 'Diterima'];
    final idx = switch (o.status) { OrderStatus.menungguBayar => -1, OrderStatus.dikemas => 0, OrderStatus.dikirim => tiba ? 2 : 1, OrderStatus.selesai => 3, _ => -1 };
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          CardBox(
            color: c.card,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(o.status == OrderStatus.dikirim && tiba ? 'Paket sudah tiba' : statusLabel(o.status), style: context.tt.titleMedium),
              Text('#${o.kode} · ${tanggalJam(o.dibuat)}', style: context.tt.labelSmall),
              if (idx >= -1 && o.status != OrderStatus.batal) ...[
                const SizedBox(height: 14),
                Row(children: [
                  for (var i = 0; i < steps.length; i++) ...[
                    Column(children: [
                      Container(width: 24, height: 24, decoration: BoxDecoration(shape: BoxShape.circle, color: i <= idx ? c.green : c.card2, border: Border.all(color: c.border)), child: i <= idx ? const Icon(Icons.check, size: 14, color: Colors.white) : null),
                      const SizedBox(height: 4),
                      Text(steps[i], style: context.tt.labelSmall!.copyWith(fontSize: 11)),
                    ]),
                    if (i < steps.length - 1) Expanded(child: Container(height: 2, margin: const EdgeInsets.only(bottom: 18), color: i < idx ? c.green : c.border)),
                  ],
                ]),
              ],
            ]),
          ),
          const SizedBox(height: 12),
          if (o.status == OrderStatus.menungguBayar)
            Btn('Bayar sekarang', onTap: () => push(context, PaymentScreen(orderIds: [o.id]))),
          if (o.status == OrderStatus.dikemas || o.status == OrderStatus.dikirim)
            Btn('Lacak paket', kind: BtnKind.outline, icon: Icons.local_shipping_outlined, onTap: () => push(context, TrackingScreen(orderId: o.id))),
          if (o.status == OrderStatus.dikirim && tiba) ...[const SizedBox(height: 10), Btn('Pesanan sudah diterima', onTap: () => _receive(context, o))],
          if (o.status == OrderStatus.selesai && items.any((i) => !i.diulas)) Btn('Beri ulasan', onTap: () => push(context, ReviewScreen(orderId: o.id))),
          const SectionLabel('Barang'),
          CardBox(
            child: Column(children: [
              Row(children: [const Icon(Icons.storefront_outlined, size: 18), const SizedBox(width: 8), Expanded(child: Text(st?.nama ?? '', style: context.tt.titleSmall))]),
              const Divider(height: 20),
              for (final it in items)
                InkWell(
                  onTap: it.productId == null ? null : () => push(context, ProductDetailScreen(productId: it.productId!)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      BkImage(it.gambar, width: 48, height: 56, radius: 8),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(it.nama, style: context.tt.titleSmall!.copyWith(fontSize: 13)),
                        Text('${it.ukuran.isEmpty ? '' : 'Ukuran ${it.ukuran} · '}Jumlah ${it.jumlah}', style: context.tt.labelSmall),
                      ])),
                      Text(rupiah(it.total), style: context.tt.titleSmall!.copyWith(fontSize: 13)),
                    ]),
                  ),
                ),
            ]),
          ),
          const SectionLabel('Pengiriman'),
          CardBox(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${o.alamat['penerima'] ?? ''} · ${o.alamat['telepon'] ?? ''}', style: context.tt.titleSmall),
            Text('${o.alamat['alamat'] ?? ''}, ${o.alamat['kota'] ?? ''}', style: context.tt.bodySmall),
            const Divider(height: 20),
            KV('Kurir', o.kurir),
            if (o.resi.isNotEmpty) KV('Nomor resi', o.resi),
            KV('Metode bayar', o.metode.isEmpty ? '-' : o.metode),
          ])),
          const SectionLabel('Rincian bayar'),
          CardBox(child: Column(children: [
            KV('Subtotal', rupiah(o.subtotal)),
            KV('Ongkos kirim', o.ongkir == 0 ? 'Gratis' : rupiah(o.ongkir)),
            if (o.diskon > 0) KV('Kupon diskon', rupiah(-o.diskon), vColor: c.green),
            const Divider(height: 20),
            KV('Total', rupiah(o.total), bold: true),
          ])),
          const SizedBox(height: 16),
          if (st != null)
            Btn('Pesan penjual', kind: BtnKind.outline, icon: Icons.chat_bubble_outline, onTap: () => push(context, ChatScreen(storeId: st.id, buyerId: o.buyerId, asSeller: false, orderKode: o.kode))),
          if (o.status == OrderStatus.menungguBayar) ...[
            const SizedBox(height: 10),
            Btn('Batalkan pesanan', kind: BtnKind.danger, onTap: () => guard(context, () => context.read<AppState>().cancelOrder(o), ok: 'Pesanan dibatalkan')),
          ],
        ]),
      ),
    );
  }
}

/// P26 Lacak paket.
class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key, required this.orderId});
  final String orderId;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final o = s.orders.firstWhere((x) => x.id == orderId);
    final st = s.storeById(o.storeId);
    final sec = s.trackingSeconds(o);
    final shipped = o.status == OrderStatus.dikirim || o.status == OrderStatus.selesai;
    final tiba = s.paketTiba(o);
    final done = o.status == OrderStatus.selesai ? trackingSteps.length : trackingSteps.where((t) => sec >= t.$1).length;
    final progress = !shipped ? 0.0 : (o.status == OrderStatus.selesai ? 1.0 : (sec / trackingTibaDetik).clamp(0.0, 1.0));
    final kota = (o.alamat['kota'] ?? 'Tujuan').toString();
    return Scaffold(
      appBar: AppBar(title: const Text('Lacak Paket')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          CardBox(
            child: SizedBox(
              height: 150,
              child: LayoutBuilder(builder: (context, box) {
                final w = box.maxWidth;
                return Stack(children: [
                  Positioned(left: 8, right: 8, top: 70, child: Container(height: 3, color: c.border)),
                  Positioned(left: 8, top: 70, child: Container(height: 3, width: (w - 16) * progress, color: c.green)),
                  Positioned(left: 0, top: 62, child: Icon(Icons.circle, size: 18, color: c.navy)),
                  Positioned(right: 0, top: 62, child: Icon(Icons.location_on, size: 22, color: c.red)),
                  Positioned(left: 0, top: 92, child: Text(st?.lokasi.split(',').last.trim() ?? '', style: context.tt.labelSmall)),
                  Positioned(right: 0, top: 92, child: Text(kota, style: context.tt.labelSmall)),
                  if (shipped) Positioned(left: ((w - 40) * progress).clamp(0, w - 40), top: 34, child: Icon(Icons.local_shipping, size: 30, color: c.text)),
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(14)),
                      child: Row(children: [
                        Icon(Icons.circle, size: 8, color: shipped && !tiba ? c.green : c.text2),
                        const SizedBox(width: 6),
                        Text(!shipped ? 'Menunggu konfirmasi toko' : (tiba ? 'Paket sudah tiba' : 'Langsung · menuju $kota'), style: context.tt.labelSmall!.copyWith(color: c.text)),
                      ]),
                    ),
                  ),
                ]);
              }),
            ),
          ),
          const SizedBox(height: 12),
          CardBox(child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(o.kurir, style: context.tt.titleSmall), Text(o.resi.isEmpty ? 'Resi muncul setelah toko mengirim' : 'Resi ${o.resi}', style: context.tt.labelSmall)])),
            if (o.resi.isNotEmpty)
              TextButton.icon(onPressed: () {
                Clipboard.setData(ClipboardData(text: o.resi.replaceAll(' ', '')));
                toast(context, 'Nomor resi disalin');
              }, icon: const Icon(Icons.copy, size: 16), label: const Text('Salin')),
          ])),
          const SectionLabel('Riwayat pengiriman'),
          if (!shipped)
            _Step(title: 'Pembayaran berhasil, menunggu toko mengirim', sub: 'Pelacakan aktif setelah toko mengirim paket', active: true)
          else ...[
            if (tiba) _Step(title: 'Paket tiba di $kota, siap diterima', sub: o.selesaiPada == null ? 'Tekan "Pesanan sudah diterima" bila paket sudah di tanganmu' : 'Diterima ${tanggalJam(o.selesaiPada!)}', active: true),
            for (var i = done - 1; i >= 0; i--)
              _Step(title: trackingSteps[i].$2, sub: tanggalJam(o.dikirimPada!.add(Duration(seconds: trackingSteps[i].$1))), active: i == done - 1 && !tiba),
          ],
          const SizedBox(height: 16),
          Btn('Hubungi kurir', kind: BtnKind.outline, onTap: shipped ? () => push(context, CourierChatScreen(order: o)) : () => toast(context, 'Kurir tersedia setelah paket dikirim')),
          const SizedBox(height: 10),
          Btn('Pesanan sudah diterima', onTap: o.status == OrderStatus.dikirim && tiba ? () => _receive(context, o) : () => toast(context, o.status == OrderStatus.selesai ? 'Pesanan sudah selesai' : 'Tombol aktif setelah paket tiba')),
        ]),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.title, required this.sub, required this.active});
  final String title;
  final String sub;
  final bool active;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 4), child: Icon(Icons.circle, size: 12, color: active ? context.bk.green : context.bk.text2)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: context.tt.titleSmall!.copyWith(color: active ? null : context.bk.text2)), Text(sub, style: context.tt.labelSmall)])),
        ]),
      );
}

/// P26b Pesan kurir (simulasi).
class CourierChatScreen extends StatefulWidget {
  const CourierChatScreen({super.key, required this.order});
  final Order order;
  @override
  State<CourierChatScreen> createState() => _CourierChatScreenState();
}

class _CourierChatScreenState extends State<CourierChatScreen> {
  late final msgs = <(bool, String)>[(false, 'Halo Kak, paket #${widget.order.kode} sedang saya antar ke alamat Kakak.')];
  final ctl = TextEditingController();
  bool typing = false;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Scaffold(
      appBar: AppBar(title: const Column(children: [Text('Pesan Kurir'), Text('Budi Santoso · Kurir', style: TextStyle(fontFamily: kFont, fontSize: 12))])),
      body: Constrained(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              for (final m in msgs)
                Align(
                  alignment: m.$1 ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 300),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(color: m.$1 ? c.navy : c.card2, borderRadius: BorderRadius.circular(16)),
                    child: Text(m.$2, style: context.tt.bodyMedium!.copyWith(color: m.$1 ? c.onNavy : c.text)),
                  ),
                ),
              if (typing) Text('Kurir sedang mengetik…', style: context.tt.labelSmall),
            ]),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(children: [
                Expanded(child: TextField(controller: ctl, decoration: const InputDecoration(hintText: 'Tulis pesan ke kurir'))),
                const SizedBox(width: 8),
                Btn('Kirim', expand: false, height: 48, onTap: () async {
                  if (ctl.text.trim().isEmpty) return;
                  setState(() {
                    msgs.add((true, ctl.text.trim()));
                    typing = true;
                  });
                  ctl.clear();
                  await Future.delayed(const Duration(milliseconds: 1400));
                  if (!mounted) return;
                  setState(() {
                    typing = false;
                    msgs.add((false, msgs.where((m) => !m.$1).length == 1 ? 'Siap Kak, nanti saya kabari kalau sudah dekat ya.' : 'Baik Kak, terima kasih. Sampai jumpa di lokasi.'));
                  });
                }),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// P27 Pesanan diterima.
class ReceivedScreen extends StatelessWidget {
  const ReceivedScreen({super.key, required this.orderId});
  final String orderId;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Constrained(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                const Spacer(),
                Container(width: 84, height: 84, decoration: BoxDecoration(color: context.bk.navy, shape: BoxShape.circle), child: const Icon(Icons.check, color: Colors.white, size: 44)),
                const SizedBox(height: 20),
                Text('PESANAN\nDITERIMA', textAlign: TextAlign.center, style: context.tt.displayMedium),
                const SizedBox(height: 10),
                Text('Terima kasih sudah mendukung pengrajin batik lokal. Pembayaran diteruskan ke penjual.', textAlign: TextAlign.center, style: context.tt.bodyMedium),
                const Spacer(),
                Btn('Beri ulasan', onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ReviewScreen(orderId: orderId)))),
                const SizedBox(height: 12),
                Btn('Ke pesanan saya', kind: BtnKind.outline, onTap: () {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  BuyerShell.tab.value = 3;
                }),
                const SizedBox(height: 12),
                Btn('Kembali ke beranda', kind: BtnKind.ghost, onTap: () {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  BuyerShell.tab.value = 0;
                }),
              ]),
            ),
          ),
        ),
      );
}

/// P27 Beri ulasan.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.orderId});
  final String orderId;
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int bintang = 0;
  final tags = <String>{};
  final ctl = TextEditingController();
  bool busy = false;
  static const labels = ['Ketuk bintang untuk menilai', 'Sangat kurang', 'Kurang', 'Cukup', 'Bagus', 'Sangat bagus'];
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final o = s.orders.firstWhere((x) => x.id == widget.orderId);
    final items = s.itemsOf(o.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Beri Ulasan')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          CardBox(child: Row(children: [
            BkImage(items.firstOrNull?.gambar ?? '', width: 56, height: 56, radius: 10),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('#${o.kode}', style: context.tt.titleSmall), Text('${items.length} barang dari pesanan ini', style: context.tt.labelSmall), Text(s.storeById(o.storeId)?.nama ?? '', style: context.tt.labelSmall)])),
          ])),
          const SectionLabel('Bagaimana kualitas produknya?'),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 1; i <= 5; i++) IconButton(iconSize: 40, onPressed: () => setState(() => bintang = i), icon: Icon(i <= bintang ? Icons.star_rounded : Icons.star_outline_rounded)),
          ]),
          Center(child: Text(labels[bintang], style: context.tt.bodySmall)),
          const SectionLabel('Apa yang kamu suka?'),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final t in tagUlasan) BkChip(t, selected: tags.contains(t), onTap: () => setState(() => tags.contains(t) ? tags.remove(t) : tags.add(t)))]),
          const SectionLabel('Tulis ulasanmu (opsional)'),
          TextField(controller: ctl, maxLines: 4, decoration: const InputDecoration(hintText: 'Ceritakan pengalamanmu dengan produk ini…')),
          const SizedBox(height: 6),
          Text('Ulasan akan tampil di halaman produk.', style: context.tt.labelSmall),
          const SizedBox(height: 20),
          Btn('Kirim ulasan', busy: busy, onTap: () async {
            if (bintang == 0) return toast(context, 'Pilih bintang dulu');
            setState(() => busy = true);
            await guard(context, () => s.submitReviews(o, bintang, ctl.text, tags.toList()), ok: 'Ulasan terkirim. Terima kasih!');
            if (context.mounted) Navigator.pop(context);
          }),
        ]),
      ),
    );
  }
}
