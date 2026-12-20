import 'package:material_ui/material_ui.dart' hide Icons;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/app_state.dart';
import '../data/content.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../util/format.dart';
import '../widgets/common.dart';
import 'buyer_home.dart';
import 'learn.dart';
import 'start.dart';
import '../theme/icons.dart';

/// P28 Akun (pembeli). Juga dipakai J20 (penjual) lewat [seller].
class AccountTab extends StatelessWidget {
  const AccountTab({super.key, this.seller = false});
  final bool seller;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final u = s.user;
    return SafeArea(
      bottom: false,
      child: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
          const PageTitle('Akun'),
          const SizedBox(height: 16),
          CardBox(
            onTap: u == null ? null : () => push(context, const EditProfileScreen()),
            child: Row(children: [
              Avatar(nama: u?.nama ?? '', size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(u == null ? 'Kamu belum masuk' : (u.nama.isEmpty ? 'Pengguna' : u.nama), style: context.tt.titleMedium),
                  Text(u == null ? 'Masuk untuk simpan favorit dan pantau pesanan' : u.email, style: context.tt.labelSmall),
                ]),
              ),
              if (u != null) Text('Ubah', style: context.tt.titleSmall),
            ]),
          ),
          const SizedBox(height: 12),
          if (u == null) ...[
            Row(children: [
              Expanded(child: Btn('Masuk', onTap: () => push(context, const LoginScreen(popOnly: true)))),
              const SizedBox(width: 10),
              Expanded(child: Btn('Daftar', kind: BtnKind.outline, onTap: () => push(context, const RegisterScreen()))),
            ]),
            const SizedBox(height: 16),
          ],
          if (u != null && !seller) ...[
            MenuRow(icon: Icons.inventory_2_outlined, title: 'Pesanan saya', subtitle: 'Status dan lacak pengiriman', onTap: () => BuyerShell.tab.value = 3),
            MenuRow(icon: Icons.place_outlined, title: 'Alamat tersimpan', subtitle: 'Alamat pengiriman', onTap: () => push(context, const AddressesScreen())),
            MenuRow(icon: Icons.favorite_border, title: 'Favorit', subtitle: 'Produk yang Anda simpan', onTap: () => push(context, const FavoritesScreen())),
          ],
          MenuRow(icon: Icons.school_outlined, title: 'Belajar dan komunitas', subtitle: 'Artikel, pelatihan, forum', onTap: () => push(context, const LearnScreen())),
          MenuRow(icon: Icons.help_outline, title: 'Pusat bantuan', subtitle: 'Hubungi tim Batik Kita', onTap: () => push(context, const HelpScreen())),
          MenuRow(
            icon: s.themeMode == ThemeMode.light ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            title: 'Tampilan',
            subtitle: switch (s.themeMode) { ThemeMode.light => 'Mode terang', ThemeMode.dark => 'Mode gelap', _ => 'Ikuti pengaturan HP' },
            onTap: () => showThemePicker(context),
          ),
          if (u != null) ...[
            if (!seller)
              s.isSeller
                  ? MenuRow(icon: Icons.storefront_outlined, title: 'Beralih ke akun penjual', subtitle: 'Kelola ${s.myStore!.nama}', onTap: () => s.setMode('penjual'))
                  : MenuRow(icon: Icons.add_business_outlined, title: 'Buka toko', subtitle: 'Jual batikmu di Batik Kita', onTap: () => push(context, const OpenStoreScreen())),
            MenuRow(icon: Icons.swap_horiz, title: 'Ganti akun', subtitle: 'Akun pembeli lain atau penjual', onTap: () async {
              await s.signOut();
              if (context.mounted) push(context, const LoginScreen());
            }),
            MenuRow(icon: Icons.logout, title: 'Keluar', danger: true, trailing: const SizedBox(), onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (d) => AlertDialog(
                  title: const Text('Keluar dari akun?'),
                  actions: [TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Batal')), TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Keluar'))],
                ),
              );
              if (ok == true) {
                await s.signOut();
                BuyerShell.tab.value = 0;
                if (context.mounted) toast(context, 'Kamu sudah keluar dari akun');
              }
            }),
          ],
          const SizedBox(height: 12),
          Center(child: Text('Batik Kita 1.0 · ${s.backend.label}', style: context.tt.labelSmall)),
        ]),
      ),
    );
  }
}

void showThemePicker(BuildContext context) {
  final s = context.read<AppState>();
  showModalBottomSheet(
    context: context,
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('TAMPILAN', style: context.tt.displaySmall),
          const SizedBox(height: 12),
          for (final m in [(ThemeMode.light, 'Mode terang', Icons.light_mode_outlined), (ThemeMode.dark, 'Mode gelap', Icons.dark_mode_outlined), (ThemeMode.system, 'Ikuti pengaturan HP', Icons.phone_android)])
            ListTile(
              leading: Icon(m.$3),
              title: Text(m.$2),
              trailing: s.themeMode == m.$1 ? const Icon(Icons.check) : null,
              onTap: () {
                s.setTheme(m.$1);
                Navigator.pop(context);
              },
            ),
        ]),
      ),
    ),
  );
}

/// P28c Ubah profil.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final u = context.read<AppState>().user!;
  late final nama = TextEditingController(text: u.nama);
  late final hp = TextEditingController(text: u.telepon);
  bool busy = false;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Ubah Profil')),
        body: Constrained(
          child: ListView(padding: const EdgeInsets.all(20), children: [
            Center(child: Avatar(nama: nama.text, size: 80)),
            const SizedBox(height: 20),
            Field(label: 'Nama lengkap', controller: nama, icon: Icons.person_outline, onChanged: (_) => setState(() {})),
            Field(label: 'Nomor HP', controller: hp, keyboard: TextInputType.phone, icon: Icons.phone_iphone),
            Text('Surel: ${u.email}', style: context.tt.bodySmall),
            const SizedBox(height: 20),
            Btn('Simpan', busy: busy, onTap: () async {
              if (nama.text.trim().length < 3) return toast(context, 'Nama minimal 3 huruf');
              setState(() => busy = true);
              await guard(context, () => context.read<AppState>().updateProfile(nama.text, hp.text), ok: 'Profil tersimpan');
              if (context.mounted) Navigator.pop(context);
            }),
          ]),
        ),
      );
}

/// P29 Alamat tersimpan.
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Alamat Tersimpan')),
      body: Constrained(
        child: Column(children: [
          Expanded(
            child: s.addresses.isEmpty
                ? const EmptyState(icon: Icons.place_outlined, title: 'Belum ada alamat tersimpan', body: 'Tambahkan alamat agar pesanan bisa dikirim.')
                : ListView(padding: const EdgeInsets.all(20), children: [
                    for (final a in s.addresses)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: CardBox(
                          onTap: () => push(context, AddressFormScreen(address: a)),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [Text(a.label, style: context.tt.titleSmall), const SizedBox(width: 8), if (a.utama) const Pill('UTAMA'), const Spacer(), const Icon(Icons.edit_outlined, size: 18)]),
                            const SizedBox(height: 6),
                            Text('${a.penerima} · ${a.telepon}', style: context.tt.bodyMedium),
                            Text(a.ringkas, style: context.tt.bodySmall),
                            if (!a.utama)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(onPressed: () => guard(context, () => s.setMainAddress(a.id), ok: 'Alamat utama diganti'), child: const Text('Jadikan utama')),
                              ),
                          ]),
                        ),
                      ),
                  ]),
          ),
          SafeArea(top: false, child: Padding(padding: const EdgeInsets.all(20), child: Btn('Tambah alamat', onTap: () => push(context, const AddressFormScreen())))),
        ]),
      ),
    );
  }
}

/// P29b Tambah / ubah alamat.
class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({super.key, this.address});
  final Address? address;
  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  late final a = widget.address;
  late final u = context.read<AppState>().user;
  late String label = a?.label ?? 'Rumah';
  late final penerima = TextEditingController(text: a?.penerima ?? u?.nama ?? '');
  late final hp = TextEditingController(text: a?.telepon ?? u?.telepon ?? '');
  late final alamat = TextEditingController(text: a?.alamat ?? '');
  late final kota = TextEditingController(text: a?.kota ?? '');
  late bool utama = a?.utama ?? false;
  final form = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(a == null ? 'Tambah Alamat' : 'Ubah Alamat')),
        body: Constrained(
          child: Form(
            key: form,
            child: ListView(padding: const EdgeInsets.all(20), children: [
              Text('LABEL', style: context.tt.labelMedium),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [for (final l in ['Rumah', 'Kantor', 'Kos', 'Lainnya']) BkChip(l, selected: label == l, onTap: () => setState(() => label = l))]),
              const SizedBox(height: 16),
              Field(label: 'Nama penerima', controller: penerima, validator: (v) => (v ?? '').trim().isEmpty ? 'Wajib diisi' : null),
              Field(label: 'Nomor HP', controller: hp, keyboard: TextInputType.phone, validator: (v) => (v ?? '').replaceAll(RegExp(r'\D'), '').length < 10 ? 'Nomor HP minimal 10 digit' : null),
              Field(label: 'Alamat lengkap', controller: alamat, maxLines: 3, hint: 'Nama jalan, nomor rumah, RT/RW, kelurahan', validator: (v) => (v ?? '').trim().length < 8 ? 'Tulis alamat lebih lengkap' : null),
              Field(label: 'Kota / kabupaten', controller: kota, validator: (v) => (v ?? '').trim().isEmpty ? 'Wajib diisi' : null),
              SwitchListTile(contentPadding: EdgeInsets.zero, value: utama, onChanged: (v) => setState(() => utama = v), title: const Text('Jadikan alamat utama')),
              const SizedBox(height: 12),
              Btn('Simpan alamat', onTap: () async {
                if (!form.currentState!.validate()) return;
                final s = context.read<AppState>();
                final n = Address(id: a?.id ?? newId('alm'), userId: s.user!.id, label: label, penerima: penerima.text.trim(), telepon: hp.text.trim(), alamat: alamat.text.trim(), kota: kota.text.trim(), utama: utama);
                await guard(context, () => s.saveAddress(n), ok: 'Alamat tersimpan');
                if (context.mounted) Navigator.pop(context);
              }),
              if (a != null) ...[
                const SizedBox(height: 10),
                Btn('Hapus alamat', kind: BtnKind.danger, onTap: () async {
                  await guard(context, () => context.read<AppState>().deleteAddress(a!.id), ok: 'Alamat dihapus');
                  if (context.mounted) Navigator.pop(context);
                }),
              ],
            ]),
          ),
        ),
      );
}

/// P30 Favorit.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.catalog.where((p) => s.favorites.contains(p.id)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Favorit')),
      body: Constrained(
        maxWidth: 720,
        child: list.isEmpty
            ? EmptyState(icon: Icons.favorite_border, title: 'Belum ada favorit', body: 'Ketuk ikon hati di halaman produk untuk menyimpannya di sini.', action: 'Lihat produk', onAction: () {
                Navigator.pop(context);
                BuyerShell.tab.value = 1;
              })
            : ListView(padding: const EdgeInsets.all(20), children: [ProductGrid(products: list, onOpen: (p) => openProduct(context, p), onAdd: (p) => quickAdd(context, p))]),
      ),
    );
  }
}

/// P31 Pusat bantuan.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Pusat Bantuan')),
        body: Constrained(
          child: ListView(padding: const EdgeInsets.all(20), children: [
            const SectionLabel('Hubungi tim Batik Kita', top: 0),
            MenuRow(icon: Icons.chat_outlined, title: 'WhatsApp', subtitle: '0812-0000-2026', onTap: () => launchUrl(Uri.parse('https://wa.me/$bantuanWa'), mode: LaunchMode.externalApplication)),
            MenuRow(icon: Icons.mail_outline, title: 'Surel', subtitle: bantuanSurel, onTap: () => launchUrl(Uri.parse('mailto:$bantuanSurel'))),
            const SectionLabel('Bantuan lain'),
            MenuRow(icon: Icons.forum_outlined, title: 'Tanya sesama pengguna', subtitle: 'Forum komunitas UMKM', onTap: () => push(context, const ForumScreen())),
            MenuRow(icon: Icons.local_shipping_outlined, title: 'Lacak pesanan', subtitle: 'Status dan resi pengiriman', onTap: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              BuyerShell.tab.value = 3;
            }),
            MenuRow(icon: Icons.menu_book_outlined, title: 'Panduan memakai Batik Kita', subtitle: 'Artikel untuk pemula', onTap: () => push(context, const LearnScreen())),
            const SectionLabel('Pertanyaan umum'),
            for (final f in const [
              ('Kapan pesanan saya dikirim?', 'Setelah pembayaran berhasil, penjual mengemas dan mengirim pesanan. Pelacakan aktif setelah penjual mengisi nomor resi.'),
              ('Bagaimana memilih ukuran baju?', 'Buka halaman produk lalu ketuk "Panduan ukuran" untuk melihat lingkar dada, panjang, dan bahu tiap ukuran.'),
              ('Bagaimana cara membuka toko?', 'Masuk ke Akun lalu pilih "Buka toko", atau daftar sebagai Penjual UMKM.'),
            ])
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(tilePadding: EdgeInsets.zero, title: Text(f.$1, style: context.tt.titleSmall), children: [Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(f.$2, style: context.tt.bodySmall))]),
              ),
          ]),
        ),
      );
}
