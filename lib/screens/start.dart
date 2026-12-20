import 'dart:async';

import 'package:material_ui/material_ui.dart' hide Icons;
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../theme/app_theme.dart';
import '../util/format.dart';
import '../widgets/common.dart';
import '../theme/icons.dart';
import 'buyer_home.dart' show BkLogo;

void popToRoot(BuildContext context) => Navigator.of(context).popUntil((r) => r.isFirst);

class SplashLoading extends StatelessWidget {
  const SplashLoading({super.key});
  @override
  Widget build(BuildContext context) => const IntroScreen();
}

/// S01 Pembuka 1–3: logo muncul, nama & slogan memudar masuk, garis memanjang.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward().whenComplete(() => widget.onDone?.call());
  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Scaffold(
      body: AnimatedBuilder(
        animation: a,
        builder: (context, _) {
          final logo = Curves.easeOutBack.transform((a.value / 0.4).clamp(0, 1));
          final text = Curves.easeOut.transform(((a.value - 0.4) / 0.35).clamp(0, 1));
          final line = Curves.easeInOut.transform(((a.value - 0.45) / 0.4).clamp(0, 1));
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Opacity(opacity: (a.value / 0.25).clamp(0, 1), child: Transform.scale(scale: 0.6 + 0.4 * logo, child: const BkLogo(size: 81))),
              const SizedBox(height: 30),
              Opacity(
                opacity: text,
                child: Transform.translate(
                  offset: Offset(0, 8 * (1 - text)),
                  child: Text('BATIK KITA', style: TextStyle(fontFamily: kFont, fontSize: 17.5, fontWeight: FontWeight.w700, letterSpacing: 3.5, color: c.text)),
                ),
              ),
              const SizedBox(height: 22),
              Container(width: 1 + 119 * line, height: 1, color: c.text2.withValues(alpha: 0.45)),
              const SizedBox(height: 21),
              Opacity(
                opacity: text,
                child: Text('BATIK TULIS NUSANTARA', style: TextStyle(fontFamily: kFont, fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 3.5, color: c.text2)),
              ),
            ]),
          );
        },
      ),
    );
  }
}

/// P01 Splash: pilih masuk sebagai pembeli / penjual, atau jelajahi tanpa akun.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final s = context.watch<AppState>();
    const white = Color(0xFFF2F1EC);
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        Align(
          alignment: Alignment.topCenter,
          child: FractionallySizedBox(
            heightFactor: 600 / 844,
            widthFactor: 1,
            child: Stack(fit: StackFit.expand, children: [
              const ColorFiltered(colorFilter: ColorFilter.matrix([0.2126, 0.7152, 0.0722, 0, 0, 0.2126, 0.7152, 0.0722, 0, 0, 0.2126, 0.7152, 0.0722, 0, 0, 0, 0, 0, 1, 0]), child: BkImage('splash')),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withValues(alpha: 0.25), Colors.transparent, c.bg.withValues(alpha: 0.85), c.bg], stops: const [0, 0.3, 0.75, 1]),
                ),
              ),
            ]),
          ),
        ),
        SafeArea(
          child: Constrained(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  _WhiteLogo(),
                  SizedBox(width: 10),
                  Text('BATIK KITA', style: TextStyle(fontFamily: kFont, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 3.5, color: white)),
                ]),
                const Spacer(),
                Text('KENAKAN\nWARISANMU.', style: TextStyle(fontFamily: kDisplay, fontSize: 52, height: 0.98, color: c.text)),
                const SizedBox(height: 22),
                Text('Belanja batik langsung dari pengrajin, dan kelola usaha batikmu dalam satu aplikasi.', style: TextStyle(fontFamily: kFont, fontSize: 15, height: 1.5, color: c.text2)),
                const SizedBox(height: 12),
                Text(s.user == null ? 'MASUK ATAU DAFTAR SEBAGAI' : 'LANJUTKAN SEBAGAI · ${s.user!.nama.toUpperCase()}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kFont, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.5, color: c.text2)),
                const SizedBox(height: 12),
                Btn('Saya pembeli', onTap: () {
                  if (s.user == null) {
                    push(context, const LoginScreen());
                    return;
                  }
                  s.setMode('pembeli');
                  s.finishOnboarding();
                }),
                const SizedBox(height: 12),
                Btn('Saya penjual UMKM', kind: BtnKind.outline, onTap: () {
                  if (s.user == null) {
                    push(context, const LoginScreen(asSeller: true));
                    return;
                  }
                  if (!s.isSeller) {
                    push(context, const OpenStoreScreen());
                    return;
                  }
                  s.setMode('penjual');
                  s.finishOnboarding();
                }),
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    onPressed: () async {
                      if (s.user == null) return s.finishOnboarding();
                      await s.signOut();
                      if (context.mounted) push(context, const LoginScreen());
                    },
                    child: Text(s.user == null ? 'Jelajahi dulu tanpa akun' : 'Bukan kamu? Ganti akun', style: TextStyle(fontFamily: kFont, fontSize: 14, fontWeight: FontWeight.w600, color: c.text2)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _WhiteLogo extends StatelessWidget {
  const _WhiteLogo();
  @override
  Widget build(BuildContext context) => Theme(data: buildTheme(BK.dark), child: const BkLogo(size: 26));
}

/// P02 / P02b Masuk.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.asSeller = false, this.popOnly = false});
  final bool asSeller;
  final bool popOnly;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late bool seller = widget.asSeller;
  final email = TextEditingController();
  final pass = TextEditingController();
  final form = GlobalKey<FormState>();
  bool busy = false;
  bool show = false;

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    final s = context.read<AppState>();
    try {
      await s.signIn(email.text, pass.text);
      s.finishOnboarding();
      if (seller) {
        if (s.isSeller) {
          s.setMode('penjual');
        } else if (mounted) {
          toast(context, 'Akun ini belum punya toko. Buka toko dulu.');
          await push(context, const OpenStoreScreen());
        }
      } else {
        s.setMode('pembeli');
      }
      if (mounted) {
        toast(context, 'Berhasil masuk');
        if (widget.popOnly && !seller) {
          Navigator.pop(context);
        } else {
          popToRoot(context);
        }
      }
    } catch (e) {
      if (mounted) toast(context, e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final demo = !context.read<AppState>().backend.isRemote;
    return Scaffold(
      appBar: AppBar(),
      body: Constrained(
        child: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.fromLTRB(24, 0, 24, 32), children: [
            const PageTitle('Masuk'),
            const SizedBox(height: 6),
            Text('Selamat datang kembali di Batik Kita.', style: context.tt.bodySmall),
            const SectionLabel('Masuk sebagai'),
            Row(children: [
              Expanded(child: BkChip('Pembeli', selected: !seller, onTap: () => setState(() => seller = false))),
              const SizedBox(width: 10),
              Expanded(child: BkChip('Penjual UMKM', selected: seller, onTap: () => setState(() => seller = true))),
            ]),
            const SizedBox(height: 20),
            Field(label: 'Surel', controller: email, hint: 'Contoh: nama@email.com', keyboard: TextInputType.emailAddress, icon: Icons.mail_outline, validator: (v) => (v ?? '').trim().isEmpty ? 'Surel wajib diisi' : null),
            Field(
              label: 'Kata sandi',
              controller: pass,
              hint: 'Masukkan kata sandi',
              obscure: !show,
              icon: Icons.lock_outline,
              suffix: IconButton(icon: Icon(show ? Icons.visibility_off_outlined : Icons.visibility_outlined), onPressed: () => setState(() => show = !show)),
              validator: (v) => (v ?? '').isEmpty ? 'Kata sandi wajib diisi' : null,
            ),
            Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => push(context, const ForgotPasswordScreen()), child: Text('Lupa kata sandi?', style: context.tt.titleSmall))),
            const SizedBox(height: 8),
            Btn('Masuk', busy: busy, onTap: submit),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('Belum punya akun? ', style: context.tt.bodySmall),
              InkWell(onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => RegisterScreen(asSeller: seller))), child: Padding(padding: const EdgeInsets.all(8), child: Text('Daftar', style: context.tt.titleSmall))),
            ]),
            if (demo) ...[
              const SizedBox(height: 16),
              CardBox(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Akun contoh (mode demo)', style: context.tt.titleSmall),
                  const SizedBox(height: 6),
                  Text('Pembeli: rifki@batikkita.id\nPenjual (Butik Zaki): zaki@batikkita.id\nKata sandi: batik123', style: context.tt.bodySmall),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: Btn('Isi pembeli', kind: BtnKind.ghost, height: 40, onTap: () => setState(() {
                          seller = false;
                          email.text = 'rifki@batikkita.id';
                          pass.text = 'batik123';
                        }))),
                    const SizedBox(width: 8),
                    Expanded(child: Btn('Isi penjual', kind: BtnKind.ghost, height: 40, onTap: () => setState(() {
                          seller = true;
                          email.text = 'zaki@batikkita.id';
                          pass.text = 'batik123';
                        }))),
                  ]),
                ]),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

/// P02g Lupa kata sandi.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final email = TextEditingController();
  bool busy = false;
  bool sent = false;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Lupa Kata Sandi')),
        body: Constrained(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            Text(sent ? 'Tautan untuk membuat kata sandi baru sudah dikirim ke ${email.text.trim()}. Cek kotak masuk atau folder spam.' : 'Masukkan surel akunmu. Kami kirim tautan untuk membuat kata sandi baru.', style: context.tt.bodyLarge),
            const SizedBox(height: 20),
            if (!sent) Field(label: 'Surel', controller: email, hint: 'Contoh: nama@email.com', keyboard: TextInputType.emailAddress, icon: Icons.mail_outline),
            Btn(sent ? 'Kembali ke masuk' : 'Kirim tautan', busy: busy, onTap: () async {
              if (sent) return Navigator.pop(context);
              if (!emailValid(email.text)) return toast(context, 'Format surel belum benar');
              setState(() => busy = true);
              try {
                await context.read<AppState>().backend.resetPassword(email.text);
                setState(() => sent = true);
              } catch (e) {
                if (context.mounted) toast(context, e.toString());
              }
              if (mounted) setState(() => busy = false);
            }),
          ]),
        ),
      );
}

/// P03 / P03b Daftar.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.asSeller = false});
  final bool asSeller;
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late bool seller = widget.asSeller;
  final nama = TextEditingController();
  final email = TextEditingController();
  final hp = TextEditingController();
  final pass = TextEditingController();
  final pass2 = TextEditingController();
  final toko = TextEditingController();
  final lokasi = TextEditingController();
  final form = GlobalKey<FormState>();
  bool setuju = false;
  bool busy = false;

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    if (!setuju) return toast(context, 'Centang persetujuan Syarat dan Kebijakan Privasi dulu');
    setState(() => busy = true);
    final s = context.read<AppState>();
    try {
      await s.signUp(nama: nama.text, email: email.text, telepon: hp.text, pass: pass.text, namaToko: seller ? toko.text : null, lokasiToko: lokasi.text);
      s.finishOnboarding();
      if (!seller) s.setMode('pembeli');
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => RegisterSuccessScreen(seller: seller)), (r) => r.isFirst);
      }
    } catch (e) {
      if (mounted) toast(context, e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Buat Akun')),
        body: Constrained(
          child: Form(
            key: form,
            child: ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 32), children: [
              Text('DAFTAR SEBAGAI', style: context.tt.labelMedium),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _RoleCard(icon: Icons.shopping_bag_outlined, title: 'Pembeli', sub: 'Belanja batik', selected: !seller, onTap: () => setState(() => seller = false))),
                const SizedBox(width: 12),
                Expanded(child: _RoleCard(icon: Icons.storefront_outlined, title: 'Penjual UMKM', sub: 'Buka toko', selected: seller, onTap: () => setState(() => seller = true))),
              ]),
              const SizedBox(height: 20),
              Field(label: seller ? 'Nama pemilik' : 'Nama lengkap', controller: nama, hint: 'Tulis nama lengkap', icon: Icons.person_outline, validator: (v) => (v ?? '').trim().length < 3 ? 'Nama minimal 3 huruf' : null),
              if (seller) ...[
                Field(label: 'Nama toko', controller: toko, hint: 'Contoh: Butik Zaki', icon: Icons.storefront_outlined, validator: (v) => (v ?? '').trim().length < 3 ? 'Nama toko wajib diisi' : null),
                Field(label: 'Lokasi toko', controller: lokasi, hint: 'Contoh: Trusmi, Cirebon', icon: Icons.place_outlined),
              ],
              Field(label: 'Surel', controller: email, hint: 'Contoh: nama@email.com', keyboard: TextInputType.emailAddress, icon: Icons.mail_outline, validator: (v) => emailValid(v ?? '') ? null : 'Format surel belum benar'),
              Field(label: 'Nomor HP', controller: hp, hint: 'Minimal 10 digit', keyboard: TextInputType.phone, icon: Icons.phone_iphone, validator: (v) => (v ?? '').replaceAll(RegExp(r'\D'), '').length < 10 ? 'Nomor HP minimal 10 digit' : null),
              Field(label: 'Kata sandi', controller: pass, hint: 'Minimal 8 karakter', obscure: true, icon: Icons.lock_outline, validator: (v) => (v ?? '').length < 8 ? 'Kata sandi minimal 8 karakter' : null),
              Field(label: 'Konfirmasi kata sandi', controller: pass2, hint: 'Ulangi kata sandi', obscure: true, icon: Icons.lock_outline, validator: (v) => v != pass.text ? 'Kata sandi belum sama' : null),
              InkWell(
                onTap: () => setState(() => setuju = !setuju),
                child: Row(children: [
                  Checkbox(value: setuju, onChanged: (v) => setState(() => setuju = v ?? false)),
                  Expanded(child: Text('Saya setuju dengan Syarat dan Kebijakan Privasi Batik Kita.', style: context.tt.bodySmall)),
                ]),
              ),
              const SizedBox(height: 16),
              Btn(seller ? 'Buka toko saya' : 'Daftar sekarang', busy: busy, onTap: submit),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Sudah punya akun? ', style: context.tt.bodySmall),
                InkWell(onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => LoginScreen(asSeller: seller))), child: Padding(padding: const EdgeInsets.all(8), child: Text('Masuk', style: context.tt.titleSmall))),
              ]),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      );
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.icon, required this.title, required this.sub, required this.selected, required this.onTap});
  final IconData icon;
  final String title;
  final String sub;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Material(
      color: c.card2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: selected ? c.text : c.border, width: selected ? 1.6 : 1)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: c.text),
            const SizedBox(height: 18),
            Text(title, style: context.tt.titleSmall),
            Text(sub, style: context.tt.labelSmall),
          ]),
        ),
      ),
    );
  }
}

/// P03f Pendaftaran berhasil.
class RegisterSuccessScreen extends StatelessWidget {
  const RegisterSuccessScreen({super.key, required this.seller});
  final bool seller;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        child: Constrained(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Spacer(),
              Container(width: 80, height: 80, decoration: BoxDecoration(color: context.bk.navy, shape: BoxShape.circle), child: const Icon(Icons.check, size: 40, color: Colors.white)),
              const SizedBox(height: 20),
              Text('AKUN BERHASIL\nDIBUAT', textAlign: TextAlign.center, style: context.tt.displayMedium),
              const SizedBox(height: 10),
              Text(seller ? 'Toko ${s.myStore?.nama ?? ''} siap dikelola. Tambahkan produk pertamamu.' : 'Halo ${s.user?.nama ?? ''}, selamat belanja batik langsung dari pengrajin.', textAlign: TextAlign.center, style: context.tt.bodyLarge),
              const Spacer(),
              Btn(seller ? 'Ke toko saya' : 'Mulai belanja', onTap: () {
                s.setMode(seller && s.isSeller ? 'penjual' : 'pembeli');
                popToRoot(context);
              }),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Buka toko untuk akun yang sudah ada.
class OpenStoreScreen extends StatefulWidget {
  const OpenStoreScreen({super.key});
  @override
  State<OpenStoreScreen> createState() => _OpenStoreScreenState();
}

class _OpenStoreScreenState extends State<OpenStoreScreen> {
  final nama = TextEditingController();
  final lokasi = TextEditingController();
  bool busy = false;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Buka Toko')),
        body: Constrained(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            Text('Jual batikmu di Batik Kita. Toko langsung tampil untuk pembeli setelah kamu menambahkan produk.', style: context.tt.bodyMedium),
            const SizedBox(height: 20),
            Field(label: 'Nama toko', controller: nama, hint: 'Contoh: Butik Zaki', icon: Icons.storefront_outlined),
            Field(label: 'Lokasi toko', controller: lokasi, hint: 'Contoh: Trusmi, Cirebon', icon: Icons.place_outlined),
            Btn('Buka toko', busy: busy, onTap: () async {
              if (nama.text.trim().length < 3) return toast(context, 'Nama toko wajib diisi');
              setState(() => busy = true);
              try {
                await context.read<AppState>().openStore(nama.text, lokasi.text);
                if (context.mounted) {
                  toast(context, 'Toko berhasil dibuka');
                  popToRoot(context);
                }
              } catch (e) {
                if (context.mounted) toast(context, e.toString());
              }
              if (mounted) setState(() => busy = false);
            }),
          ]),
        ),
      );
}

/// Dipanggil sebelum aksi yang perlu akun. Mengembalikan true bila sudah masuk.
Future<bool> requireLogin(BuildContext context, {String pesan = 'Masuk dulu untuk melanjutkan'}) async {
  if (context.read<AppState>().user != null) return true;
  toast(context, pesan);
  await push(context, const LoginScreen(popOnly: true));
  return context.mounted && context.read<AppState>().user != null;
}
