import 'package:material_ui/material_ui.dart' hide Icons;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/app_state.dart';
import '../data/content.dart';
import '../theme/app_theme.dart';
import '../util/format.dart';
import '../widgets/common.dart';
import 'start.dart';
import '../theme/icons.dart';

/// U01 Belajar & komunitas.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Belajar & Komunitas')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          InkWell(
            onTap: () => push(context, const TrainingScreen()),
            borderRadius: BorderRadius.circular(20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 170,
                child: Stack(fit: StackFit.expand, children: [
                  const BkImage('kat_sekitar'),
                  const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black87]))),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Pill(s.trainingsJoined.contains(pelatihan.id) ? 'TERDAFTAR' : 'PELATIHAN'),
                      const Spacer(),
                      Text(pelatihan.judul, style: const TextStyle(fontFamily: kFont, fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                      const Text('Sabtu, 19 Des  |  Daring', style: TextStyle(fontFamily: kFont, fontSize: 12, color: Colors.white)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
          const SectionLabel('Artikel'),
          Row(children: [
            for (final a in artikelList)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: CardBox(
                    padding: const EdgeInsets.all(8),
                    onTap: () => push(context, ArticleScreen(artikel: a)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      AspectRatio(aspectRatio: 1.5, child: BkImage(a.gambar, radius: 12)),
                      const SizedBox(height: 8),
                      Text(a.judul, maxLines: 3, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall!.copyWith(fontSize: 13)),
                      Text('${a.menit} menit baca', style: context.tt.labelSmall),
                    ]),
                  ),
                ),
              ),
          ]),
          const SectionLabel('Untuk usaha Anda'),
          MenuRow(icon: Icons.account_balance_outlined, title: 'Info permodalan UMKM', subtitle: 'KUR dan tips mengajukan modal', onTap: () => push(context, const FundingScreen())),
          MenuRow(icon: Icons.forum_outlined, title: 'Forum komunitas UMKM', subtitle: 'Diskusi sesama pelaku usaha', onTap: () => push(context, const ForumScreen())),
        ]),
      ),
    );
  }
}

/// U02 / U02b Artikel.
class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.artikel});
  final Artikel artikel;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Artikel')),
        body: Constrained(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
            AspectRatio(aspectRatio: 1.6, child: BkImage(artikel.gambar, radius: 20)),
            const SizedBox(height: 16),
            Text('ARTIKEL · ${artikel.menit} MENIT BACA', style: context.tt.labelMedium),
            const SizedBox(height: 6),
            Text(artikel.judul.toUpperCase(), style: context.tt.displaySmall),
            const SizedBox(height: 12),
            for (final (i, b) in artikel.bagian.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 36, child: Text((i + 1).toString().padLeft(2, '0'), style: context.tt.displaySmall!.copyWith(color: context.bk.green, fontSize: 22))),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(b.$1, style: context.tt.titleMedium), const SizedBox(height: 4), Text(b.$2, style: context.tt.bodyMedium)])),
                ]),
              ),
            Text(artikel.sumber, style: context.tt.labelSmall),
            const SizedBox(height: 20),
            Btn('Kembali ke belajar', kind: BtnKind.outline, onTap: () => Navigator.pop(context)),
          ]),
        ),
      );
}

/// U03 Pelatihan.
class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final joined = s.trainingsJoined.contains(pelatihan.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Pelatihan')),
      body: Constrained(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          Stack(children: [AspectRatio(aspectRatio: 1.6, child: BkImage('kat_sekitar', radius: 20)), const Positioned(left: 12, top: 12, child: Pill('GRATIS'))]),
          const SizedBox(height: 16),
          Text(pelatihan.judul, style: context.tt.headlineSmall!.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final r in [(Icons.event_outlined, pelatihan.waktu), (Icons.videocam_outlined, pelatihan.tempat), (Icons.groups_outlined, pelatihan.peserta)])
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [Icon(r.$1, size: 20), const SizedBox(width: 10), Expanded(child: Text(r.$2, style: context.tt.bodyMedium))])),
          const SectionLabel('Yang akan dipelajari'),
          for (final m in pelatihan.materi) Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [const Icon(Icons.check_circle_outline, size: 18), const SizedBox(width: 10), Expanded(child: Text(m, style: context.tt.bodyMedium))])),
          const SizedBox(height: 20),
          Btn(joined ? 'Sudah terdaftar' : 'Daftar pelatihan', kind: joined ? BtnKind.ghost : BtnKind.primary, onTap: joined
              ? null
              : () async {
                  if (!await requireLogin(context, pesan: 'Masuk dulu untuk mendaftar')) return;
                  if (!context.mounted) return;
                  context.read<AppState>().joinTraining(pelatihan.id);
                  toast(context, 'Terdaftar! Tautan kelas dikirim ke surelmu.');
                }),
        ]),
      ),
    );
  }
}

/// U04 Info permodalan.
class FundingScreen extends StatelessWidget {
  const FundingScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Info Permodalan')),
        body: Constrained(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
            Text('Rangkuman jalur modal untuk UMKM. Ketentuan bisa berubah, selalu cek sumber resmi.', style: context.tt.bodySmall),
            const SectionLabel('Program pemerintah'),
            CardBox(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Kredit Usaha Rakyat (KUR)', style: context.tt.titleMedium),
              const SizedBox(height: 4),
              Text('Disalurkan lewat bank penyalur seperti BRI, BNI, Mandiri, BSI, dan BTN.', style: context.tt.bodySmall),
              const SizedBox(height: 10),
              for (final t in ['Bunga 6% per tahun (ketentuan 2026)', 'Rp100 juta tanpa agunan tambahan'])
                Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [const Icon(Icons.check, size: 18), const SizedBox(width: 8), Expanded(child: Text(t, style: context.tt.bodyMedium))])),
              const SizedBox(height: 6),
              Btn('Cek ketentuan resmi: kur.ekon.go.id', kind: BtnKind.outline, height: 44, onTap: () => launchUrl(Uri.parse(kurUrl), mode: LaunchMode.externalApplication)),
            ])),
            const SizedBox(height: 12),
            CardBox(color: context.bk.red.withValues(alpha: 0.12), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.error_outline, color: context.bk.red),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Waspada penipuan', style: context.tt.titleSmall!.copyWith(color: context.bk.red)),
                Text('Pengajuan KUR resmi tidak dipungut biaya di awal. Jangan beri data pribadi lewat tautan tidak resmi.', style: context.tt.bodySmall),
              ])),
            ])),
            const SectionLabel('Siapkan dokumen'),
            Text('KTP, KK, surat keterangan usaha, dan catatan keuangan. Laporan dari Batik Kita bisa menjadi bukti usaha berjalan.', style: context.tt.bodyMedium),
            const SizedBox(height: 12),
            Text('Sumber: Kemenko Perekonomian (ekon.go.id) dan bank penyalur, 2026.', style: context.tt.labelSmall),
            const SizedBox(height: 20),
            Btn('Tanya di forum UMKM', onTap: () => push(context, const ForumScreen())),
          ]),
        ),
      );
}

/// U05 Forum komunitas.
class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});
  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  String kat = 'Terbaru';
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.topics.where((t) => kat == 'Terbaru' || t.kategori == kat).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Forum Komunitas')),
      body: Constrained(
        child: Column(children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: s.refresh,
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [for (final k in ['Terbaru', ...kategoriForum]) Padding(padding: const EdgeInsets.only(right: 8), child: BkChip(k, selected: kat == k, onTap: () => setState(() => kat = k)))]),
                ),
                const SizedBox(height: 16),
                if (list.isEmpty) const EmptyState(icon: Icons.forum_outlined, title: 'Belum ada diskusi'),
                for (final t in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CardBox(
                      onTap: () => push(context, TopicScreen(topicId: t.id)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.judul, style: context.tt.titleMedium),
                        const SizedBox(height: 10),
                        Row(children: [
                          Avatar(nama: t.nama, size: 28),
                          const SizedBox(width: 8),
                          Pill(t.kategori),
                          const Spacer(),
                          Text('${s.replies.where((r) => r.topicId == t.id).length} balasan', style: context.tt.labelSmall),
                        ]),
                      ]),
                    ),
                  ),
              ]),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Btn('Tulis diskusi baru', onTap: () async {
                if (!await requireLogin(context, pesan: 'Masuk dulu untuk menulis diskusi')) return;
                if (context.mounted) push(context, const NewTopicScreen());
              }),
            ),
          ),
        ]),
      ),
    );
  }
}

/// U06 Detail diskusi.
class TopicScreen extends StatefulWidget {
  const TopicScreen({super.key, required this.topicId});
  final String topicId;
  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  final ctl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = s.topics.firstWhere((x) => x.id == widget.topicId);
    final rs = s.replies.where((r) => r.topicId == t.id).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Diskusi')),
      body: Constrained(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
              Row(children: [
                Avatar(nama: t.nama, size: 40),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t.nama, style: context.tt.titleSmall), Text(t.peran, style: context.tt.labelSmall)])),
                Pill(t.kategori),
              ]),
              const SizedBox(height: 14),
              Text(t.judul, style: context.tt.titleLarge),
              const SizedBox(height: 6),
              Text(t.isi, style: context.tt.bodyMedium),
              SectionLabel('Balasan (${rs.length})'),
              for (final r in rs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CardBox(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Avatar(nama: r.nama, size: 32),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${r.userId != null && r.userId == s.user?.id ? 'Kamu' : r.nama}  ·  ${waktuLalu(r.dibuat)}', style: context.tt.labelSmall),
                        const SizedBox(height: 4),
                        Text(r.isi, style: context.tt.bodyMedium),
                      ])),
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
                Expanded(child: TextField(controller: ctl, minLines: 1, maxLines: 3, decoration: const InputDecoration(hintText: 'Tulis balasan…'))),
                const SizedBox(width: 8),
                Btn('Kirim', expand: false, height: 48, onTap: () async {
                  if (ctl.text.trim().isEmpty) return;
                  if (!await requireLogin(context, pesan: 'Masuk dulu untuk membalas')) return;
                  if (!context.mounted) return;
                  final txt = ctl.text;
                  ctl.clear();
                  await guard(context, () => context.read<AppState>().addReply(t.id, txt), ok: 'Balasan terkirim');
                }),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// U07 Tulis diskusi.
class NewTopicScreen extends StatefulWidget {
  const NewTopicScreen({super.key});
  @override
  State<NewTopicScreen> createState() => _NewTopicScreenState();
}

class _NewTopicScreenState extends State<NewTopicScreen> {
  String kat = kategoriForum.first;
  final judul = TextEditingController();
  final isi = TextEditingController();
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tulis Diskusi')),
        body: Constrained(
          child: ListView(padding: const EdgeInsets.all(20), children: [
            Text('KATEGORI', style: context.tt.labelMedium),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [for (final k in kategoriForum) BkChip(k, selected: kat == k, onTap: () => setState(() => kat = k))]),
            const SizedBox(height: 16),
            Field(label: 'Judul', controller: judul, hint: 'Contoh: Cara menentukan harga kain tulis?'),
            Field(label: 'Isi diskusi', controller: isi, maxLines: 6, hint: 'Ceritakan pertanyaan atau pengalamanmu'),
            Btn('Terbitkan', onTap: () async {
              if (judul.text.trim().length < 8) return toast(context, 'Judul minimal 8 karakter');
              final t = await context.read<AppState>().addTopic(kat, judul.text, isi.text);
              if (context.mounted) {
                toast(context, 'Diskusi diterbitkan');
                Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => TopicScreen(topicId: t.id)));
              }
            }),
          ]),
        ),
      );
}
