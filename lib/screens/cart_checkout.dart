import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Icons;
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../util/format.dart';
import '../widgets/common.dart';
import 'account.dart';
import 'buyer_home.dart';
import 'orders.dart';
import 'start.dart';
import '../theme/icons.dart';

/// P15 Keranjang (tab).
class CartTab extends StatelessWidget {
  const CartTab({super.key, this.standalone = false});
  final bool standalone;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final items = s.cart;
    final byStore = <String, List<CartItem>>{};
    for (final it in items) {
      final p = s.productById(it.productId);
      if (p != null) byStore.putIfAbsent(p.storeId, () => []).add(it);
    }
    final body = items.isEmpty
        ? EmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'Keranjang masih kosong',
            body: 'Yuk pilih kain atau pakaian batik dari pengrajin.',
            action: 'Mulai belanja',
            onAction: () {
              if (standalone) Navigator.pop(context);
              BuyerShell.tab.value = 1;
            },
          )
        : Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), children: [
                for (final e in byStore.entries) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(children: [const Icon(Icons.storefront_outlined, size: 20), const SizedBox(width: 8), Text(s.storeById(e.key)?.nama ?? '', style: context.tt.titleMedium)]),
                  ),
                  for (final it in e.value) _CartRow(item: it),
                ],
                const SectionLabel('Rincian pesanan'),
                for (final it in items)
                  Builder(builder: (_) {
                    final p = s.productById(it.productId)!;
                    final varian = it.ukuran.isNotEmpty ? 'Ukuran ${it.ukuran}' : p.meta.split('·').last.trim();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text.rich(TextSpan(children: [
                        TextSpan(text: p.nama, style: context.tt.titleSmall!.copyWith(fontSize: 13)),
                        TextSpan(text: '  ·  $varian  ×${it.jumlah}', style: context.tt.bodySmall),
                      ])),
                    );
                  }),
              ]),
            ),
            Container(
              decoration: BoxDecoration(color: c.card, border: Border(top: BorderSide(color: c.border)), borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(children: [
                KV('Jumlah barang', '${s.cartCount} barang'),
                KV('Total belanja', rupiah(s.cartSubtotal()), bold: true),
                Align(alignment: Alignment.centerLeft, child: Text('Ongkir dihitung di langkah berikutnya', style: context.tt.labelSmall)),
                const SizedBox(height: 12),
                Btn('Lanjut ke pengiriman', onTap: () async {
                  if (!await requireLogin(context, pesan: 'Masuk atau daftar dulu untuk memesan')) return;
                  if (context.mounted) push(context, CheckoutScreen(items: List.of(context.read<AppState>().cart)));
                }),
              ]),
            ),
          ]);
    return SafeArea(
      bottom: false,
      child: Constrained(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
            child: Row(children: [
              if (standalone) Padding(padding: const EdgeInsets.only(right: 8), child: CircleIcon(Icons.arrow_back, onTap: () => Navigator.pop(context))),
              const Expanded(child: PageTitle('Keranjang')),
              if (items.isNotEmpty)
                TextButton(
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (d) => AlertDialog(
                        title: const Text('Kosongkan keranjang?'),
                        content: const Text('Semua barang di keranjang akan dihapus.'),
                        actions: [TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Batal')), TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Kosongkan'))],
                      ),
                    );
                    if (ok == true && context.mounted) {
                      context.read<AppState>().clearCart();
                      toast(context, 'Keranjang dikosongkan');
                    }
                  },
                  child: Text('Kosongkan', style: context.tt.titleSmall),
                ),
            ]),
          ),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: CartTab(standalone: true));
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.item});
  final CartItem item;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final p = s.productById(item.productId)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CardBox(
        padding: const EdgeInsets.all(12),
        onTap: () => openProduct(context, p),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          BkImage(p.gambarUtama, width: 72, height: 88, radius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Text(p.nama, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall)),
                InkWell(onTap: () => context.read<AppState>().removeFromCart(item), child: Padding(padding: const EdgeInsets.all(4), child: Icon(Icons.delete_outline, color: context.bk.text2))),
              ]),
              Text(item.ukuran.isEmpty ? p.meta : 'Ukuran ${item.ukuran}', style: context.tt.labelSmall),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: Text(rupiah(s.hargaOf(p) * item.jumlah), style: context.tt.titleSmall!.copyWith(fontWeight: FontWeight.w700))),
                QtyStepper(
                  value: item.jumlah,
                  onMinus: () => context.read<AppState>().changeCartQty(item, -1),
                  onPlus: () {
                    final e = context.read<AppState>().changeCartQty(item, 1);
                    if (e != null) toast(context, e);
                  },
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// P18 Konfirmasi pesanan.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.items});
  final List<CartItem> items;
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Kurir kurir = daftarKurir.first;
  bool diskon = false;
  bool ongkir = false;
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final items = widget.items.where((i) => s.productById(i.productId) != null).toList();
    final a = s.mainAddress;
    final sub = s.cartSubtotal(items);
    final stores = items.map((i) => s.productById(i.productId)!.storeId).toSet();
    final ongkirTotal = stores.fold<int>(0, (t, sid) => t + ((ongkir || s.gratisOngkirToko(sid)) ? 0 : kurir.ongkir));
    final disk = diskon ? (kuponDiskon > sub ? sub : kuponDiskon) : 0;
    final total = sub + ongkirTotal - disk;
    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi Pesanan')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          const SectionLabel('Alamat pengiriman', top: 8),
          CardBox(
            onTap: () => push(context, const AddressesScreen()),
            child: Row(children: [
              const Icon(Icons.place_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: a == null
                    ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Tambah alamat pengiriman', style: context.tt.titleSmall), Text('Wajib diisi sebelum memilih pembayaran', style: context.tt.labelSmall!.copyWith(color: c.red))])
                    : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${a.penerima} · ${a.telepon}', style: context.tt.titleSmall), Text(a.ringkas, style: context.tt.bodySmall)]),
              ),
              const Icon(Icons.chevron_right),
            ]),
          ),
          SectionLabel('Pesanan (${items.fold<int>(0, (t, i) => t + i.jumlah)} barang)'),
          CardBox(
            child: Column(children: [
              for (final it in items)
                Builder(builder: (_) {
                  final p = s.productById(it.productId)!;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      BkImage(p.gambarUtama, width: 44, height: 52, radius: 8),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.nama, style: context.tt.titleSmall!.copyWith(fontSize: 13)),
                        Text('${s.storeById(p.storeId)?.nama ?? ''} · ${it.ukuran.isEmpty ? '' : 'Ukuran ${it.ukuran} · '}Jumlah ${it.jumlah}', style: context.tt.labelSmall),
                      ])),
                      Text(rupiah(s.hargaOf(p) * it.jumlah), style: context.tt.titleSmall!.copyWith(fontSize: 13)),
                    ]),
                  );
                }),
            ]),
          ),
          const SectionLabel('Pengiriman'),
          for (final k in daftarKurir)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CardBox(
                onTap: () => setState(() => kurir = k),
                color: kurir == k ? c.card : null,
                child: Row(children: [
                  Icon(kurir == k ? Icons.radio_button_checked : Icons.radio_button_off),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(k.nama, style: context.tt.titleSmall), Text(k.estimasi, style: context.tt.labelSmall)])),
                  Text(rupiah(k.ongkir), style: context.tt.titleSmall),
                ]),
              ),
            ),
          const SectionLabel('Kupon'),
          _Kupon(title: 'Diskon Rp25.000', sub: 'Kupon toko', value: '-Rp25.000', on: diskon, onTap: () => setState(() => diskon = !diskon)),
          _Kupon(title: 'Gratis ongkir', sub: 'Potong seluruh ongkos kirim', value: 'Gratis', on: ongkir, onTap: () => setState(() => ongkir = !ongkir)),
          const SectionLabel('Rincian bayar'),
          CardBox(
            child: Column(children: [
              KV('Subtotal', rupiah(sub)),
              KV('Ongkos kirim${stores.length > 1 ? ' (${stores.length} toko)' : ''}', ongkirTotal == 0 ? 'Gratis' : rupiah(ongkirTotal)),
              if (disk > 0) KV('Kupon diskon', rupiah(-disk), vColor: c.green),
              const Divider(height: 20),
              KV('Total bayar', rupiah(total), bold: true),
            ]),
          ),
          const SizedBox(height: 20),
          Btn('Pilih pembayaran', busy: busy, onTap: () async {
            if (a == null) {
              toast(context, 'Isi alamat pengiriman dulu');
              push(context, const AddressFormScreen());
              return;
            }
            for (final it in items) {
              final p = s.productById(it.productId)!;
              if (p.stok < it.jumlah || (it.ukuran.isNotEmpty && p.stokUkuranOf(it.ukuran) < it.jumlah)) return toast(context, 'Stok ${p.nama} tidak cukup');
            }
            setState(() => busy = true);
            try {
              final ids = await s.checkout(items: items, alamat: a, kurir: kurir, pakaiDiskon: diskon, gratisOngkir: ongkir);
              if (context.mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => PaymentScreen(orderIds: ids)));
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

class _Kupon extends StatelessWidget {
  const _Kupon({required this.title, required this.sub, required this.value, required this.on, required this.onTap});
  final String title;
  final String sub;
  final String value;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: CardBox(
          onTap: onTap,
          child: Row(children: [
            Icon(on ? Icons.check_box : Icons.check_box_outline_blank),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: context.tt.titleSmall), Text(sub, style: context.tt.labelSmall)])),
            Text(value, style: context.tt.titleSmall!.copyWith(color: context.bk.green)),
          ]),
        ),
      );
}

int _total(AppState s, List<String> ids) => s.orders.where((o) => ids.contains(o.id)).fold(0, (a, o) => a + o.total);

/// P19 Pilih pembayaran.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.orderIds});
  final List<String> orderIds;
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String metode = 'QRIS';
  static const groups = [
    ('', [('QRIS', 'Satu kode untuk semua m-banking dan dompet digital')]),
    ('Dompet digital', [('GoPay', ''), ('OVO', ''), ('DANA', ''), ('ShopeePay', '')]),
    ('Transfer bank · rekening virtual', [('BCA', ''), ('BNI', ''), ('BRI', ''), ('Mandiri', '')]),
    ('Lainnya', [('COD', 'Bayar tunai ke kurir saat barang tiba')]),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final total = _total(s, widget.orderIds);
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Pembayaran')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          CardBox(color: context.bk.highlight, child: Row(children: [
            Text('Total tagihan', style: context.tt.bodyMedium!.copyWith(color: context.bk.onHighlight)),
            const Spacer(),
            Text(rupiah(total), style: context.tt.displaySmall!.copyWith(color: context.bk.onHighlight)),
          ])),
          for (final g in groups) ...[
            if (g.$1.isNotEmpty) SectionLabel(g.$1) else const SizedBox(height: 16),
            for (final m in g.$2)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CardBox(
                  onTap: () => setState(() => metode = m.$1),
                  color: metode == m.$1 ? context.bk.card : null,
                  child: Row(children: [
                    Icon(metode == m.$1 ? Icons.radio_button_checked : Icons.radio_button_off),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(m.$1 == 'COD' ? 'Bayar di tempat (COD)' : (['BCA', 'BNI', 'BRI', 'Mandiri'].contains(m.$1) ? '${m.$1} Virtual Account' : m.$1), style: context.tt.titleSmall),
                      if (m.$2.isNotEmpty) Text(m.$2, style: context.tt.labelSmall),
                    ])),
                  ]),
                ),
              ),
          ],
          const SizedBox(height: 12),
          Btn('Bayar sekarang', onTap: () {
            final page = switch (metode) {
              'BCA' || 'BNI' || 'BRI' || 'Mandiri' => PayVaScreen(orderIds: widget.orderIds, bank: metode),
              'COD' => PayCodScreen(orderIds: widget.orderIds),
              _ => PayQrisScreen(orderIds: widget.orderIds, metode: metode),
            };
            push(context, page);
          }),
        ]),
      ),
    );
  }
}

Future<void> _confirmPaid(BuildContext context, List<String> ids, String metode) async {
  final s = context.read<AppState>();
  try {
    await s.payOrders(ids, metode);
    if (context.mounted) Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => PaySuccessScreen(orderIds: ids)), (r) => r.isFirst);
  } catch (e) {
    if (context.mounted) toast(context, e.toString());
  }
}

/// P20 Bayar QRIS / dompet digital.
class PayQrisScreen extends StatelessWidget {
  const PayQrisScreen({super.key, required this.orderIds, required this.metode});
  final List<String> orderIds;
  final String metode;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final total = _total(s, orderIds);
    final kode = s.orders.where((o) => orderIds.contains(o.id)).map((o) => o.kode).join(',');
    return Scaffold(
      appBar: AppBar(title: Text('Bayar dengan $metode')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          CardBox(color: context.bk.highlight, child: Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Total tagihan', style: context.tt.labelSmall!.copyWith(color: context.bk.onHighlight)), Text(rupiah(total), style: context.tt.titleLarge!.copyWith(color: context.bk.onHighlight))]),
            const Spacer(),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('Bayar sebelum', style: context.tt.labelSmall!.copyWith(color: context.bk.onHighlight)), Text('23.59 hari ini', style: context.tt.titleSmall!.copyWith(color: context.bk.onHighlight))]),
          ])),
          const SizedBox(height: 20),
          if (metode == 'QRIS') Center(child: FakeQr(kode, size: 220)) else Center(child: Column(children: [
            Icon(Icons.account_balance_wallet_outlined, size: 72, color: context.bk.text),
            const SizedBox(height: 8),
            Text('Kamu akan diarahkan ke aplikasi $metode untuk menyetujui pembayaran.', textAlign: TextAlign.center, style: context.tt.bodyMedium),
          ])),
          const SizedBox(height: 16),
          Text(metode == 'QRIS' ? 'Pindai dengan aplikasi m-banking atau dompet digital yang mendukung QRIS.' : 'Ini simulasi pembayaran untuk prototipe.', textAlign: TextAlign.center, style: context.tt.bodySmall),
          const SizedBox(height: 24),
          if (metode == 'QRIS') ...[Btn('Simpan kode QR', kind: BtnKind.outline, onTap: () => toast(context, 'Kode QR disimpan ke galeri')), const SizedBox(height: 12)],
          Btn('Saya sudah bayar', onTap: () => _confirmPaid(context, orderIds, metode)),
          const SizedBox(height: 8),
          TextButton(onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => PayFailScreen(orderIds: orderIds))), child: const Text('Simulasikan pembayaran gagal')),
        ]),
      ),
    );
  }
}

/// P21 Transfer bank (rekening virtual).
class PayVaScreen extends StatelessWidget {
  const PayVaScreen({super.key, required this.orderIds, required this.bank});
  final List<String> orderIds;
  final String bank;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final total = _total(s, orderIds);
    final prefix = {'BCA': '8808', 'BNI': '8241', 'BRI': '2626', 'Mandiri': '8900'}[bank]!;
    final va = '$prefix 0812 ${(total ~/ 1000).toString().padLeft(4, '0').substring(0, 4)} ${orderIds.first.hashCode.abs().toString().padLeft(4, '0').substring(0, 4)}';
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer Bank')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          CardBox(color: context.bk.highlight, child: Row(children: [Text('Total tagihan', style: context.tt.bodyMedium!.copyWith(color: context.bk.onHighlight)), const Spacer(), Text(rupiah(total), style: context.tt.titleLarge!.copyWith(color: context.bk.onHighlight))])),
          SectionLabel('Nomor rekening virtual $bank'),
          CardBox(child: Row(children: [
            Expanded(child: Text(va, style: context.tt.headlineSmall!.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1))),
            TextButton.icon(onPressed: () {
              Clipboard.setData(ClipboardData(text: va.replaceAll(' ', '')));
              toast(context, 'Nomor rekening disalin');
            }, icon: const Icon(Icons.copy, size: 16), label: const Text('Salin')),
          ])),
          Padding(padding: const EdgeInsets.only(top: 6), child: Text('Nomor khusus untuk pesanan ini', style: context.tt.labelSmall)),
          const SectionLabel('Cara bayar'),
          for (final (i, t) in ['Buka aplikasi m-banking atau ATM bank pilihan.', 'Pilih menu transfer ke rekening virtual.', 'Masukkan nomor di atas, pastikan nama toko dan nominal sesuai.', 'Simpan bukti bayar.'].indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 26, height: 26, alignment: Alignment.center, decoration: BoxDecoration(color: context.bk.navy, shape: BoxShape.circle), child: Text('${i + 1}', style: const TextStyle(fontFamily: kFont, color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))),
                const SizedBox(width: 12),
                Expanded(child: Text(t, style: context.tt.bodyMedium)),
              ]),
            ),
          const SizedBox(height: 20),
          Btn('Saya sudah transfer', onTap: () => _confirmPaid(context, orderIds, 'Transfer $bank')),
          TextButton(onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => PayFailScreen(orderIds: orderIds))), child: const Text('Simulasikan pembayaran gagal')),
        ]),
      ),
    );
  }
}

class PayCodScreen extends StatelessWidget {
  const PayCodScreen({super.key, required this.orderIds});
  final List<String> orderIds;
  @override
  Widget build(BuildContext context) {
    final total = _total(context.watch<AppState>(), orderIds);
    return Scaffold(
      appBar: AppBar(title: const Text('Bayar di Tempat')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Icon(Icons.local_shipping_outlined, size: 72, color: context.bk.text),
          const SizedBox(height: 12),
          Text('Siapkan uang tunai ${rupiah(total)} untuk dibayarkan ke kurir saat paket tiba.', textAlign: TextAlign.center, style: context.tt.bodyLarge),
          const SizedBox(height: 24),
          Btn('Konfirmasi pesanan', onTap: () => _confirmPaid(context, orderIds, 'COD')),
        ]),
      ),
    );
  }
}

/// P22 Pembayaran berhasil.
class PaySuccessScreen extends StatelessWidget {
  const PaySuccessScreen({super.key, required this.orderIds});
  final List<String> orderIds;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final os = s.orders.where((o) => orderIds.contains(o.id)).toList();
    final n = os.fold<int>(0, (a, o) => a + s.itemsOf(o.id).fold<int>(0, (b, i) => b + i.jumlah));
    return Scaffold(
      body: SafeArea(
        child: Constrained(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const SizedBox(height: 32),
            Center(child: Container(width: 84, height: 84, decoration: BoxDecoration(color: context.bk.green, shape: BoxShape.circle), child: const Icon(Icons.check, color: Colors.white, size: 44))),
            const SizedBox(height: 20),
            Text('PEMBAYARAN\nBERHASIL', textAlign: TextAlign.center, style: context.tt.displayMedium),
            const SizedBox(height: 8),
            Text('Pesanan Anda diteruskan ke penjual untuk dikemas.', textAlign: TextAlign.center, style: context.tt.bodyMedium),
            const SizedBox(height: 24),
            CardBox(child: Column(children: [
              KV('Nomor pesanan', os.map((o) => '#${o.kode}').join(', ')),
              KV('Jumlah barang', '$n barang'),
              KV('Total dibayar', rupiah(os.fold(0, (a, o) => a + o.total))),
              const KV('Status', 'Menunggu dikemas'),
            ])),
            const SizedBox(height: 28),
            Btn('Lihat pesanan', onTap: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              BuyerShell.tab.value = 3;
              if (os.length == 1) push(context, OrderDetailScreen(orderId: os.first.id));
            }),
            const SizedBox(height: 12),
            Btn('Kembali belanja', kind: BtnKind.outline, onTap: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              BuyerShell.tab.value = 0;
            }),
          ]),
        ),
      ),
    );
  }
}

/// P23 Pembayaran gagal.
class PayFailScreen extends StatelessWidget {
  const PayFailScreen({super.key, required this.orderIds});
  final List<String> orderIds;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: Constrained(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            Center(child: Container(width: 84, height: 84, decoration: BoxDecoration(color: context.bk.red, shape: BoxShape.circle), child: const Icon(Icons.close, color: Colors.white, size: 44))),
            const SizedBox(height: 20),
            Text('PEMBAYARAN\nBELUM DITERIMA', textAlign: TextAlign.center, style: context.tt.displayMedium),
            const SizedBox(height: 10),
            Text('Kami belum menerima pembayaran untuk pesanan ini. Pesanan tetap tersimpan selama batas waktu bayar.', textAlign: TextAlign.center, style: context.tt.bodyMedium),
            const SizedBox(height: 8),
            Text('Jika saldo sudah terpotong, simpan bukti bayar lalu hubungi penjual.', textAlign: TextAlign.center, style: context.tt.bodySmall),
            const SizedBox(height: 28),
            Btn('Coba bayar lagi', onTap: () => Navigator.pop(context)),
            const SizedBox(height: 12),
            Btn('Pilih metode lain', kind: BtnKind.outline, onTap: () => Navigator.pop(context)),
          ]),
        ),
      );
}
