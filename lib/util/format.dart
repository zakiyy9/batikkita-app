import 'dart:math';

String rupiah(num value, {bool sign = false}) {
  final v = value.round();
  final neg = v < 0;
  final s = v.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  final prefix = neg ? '-Rp' : (sign ? '+Rp' : 'Rp');
  return '$prefix$buf';
}

String angka(num v) => rupiah(v).substring(2);

const bulan = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
const bulanPendek = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
const hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const hariPendek = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

String tanggal(DateTime d) => '${d.day} ${bulan[d.month - 1]} ${d.year}';
String tanggalPendek(DateTime d) => '${d.day} ${bulanPendek[d.month - 1]}';
String tanggalHari(DateTime d) => '${hari[d.weekday - 1]}, ${tanggal(d)}';
String jam(DateTime d) => '${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';
String tanggalJam(DateTime d) => '${tanggalPendek(d)}, ${jam(d)}';

DateTime hariSaja(DateTime d) => DateTime(d.year, d.month, d.day);
bool hariSama(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

String waktuLalu(DateTime d, [DateTime? now]) {
  final n = now ?? DateTime.now();
  final diff = n.difference(d);
  if (diff.inMinutes < 1) return 'baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
  if (diff.inHours < 24 && hariSama(n, d)) return '${diff.inHours} jam lalu';
  if (diff.inDays < 1 || hariSama(n.subtract(const Duration(days: 1)), hariSaja(d))) return 'kemarin';
  if (diff.inDays < 7) return '${diff.inDays} hari lalu';
  if (diff.inDays < 30) return '${diff.inDays ~/ 7} minggu lalu';
  return tanggalPendek(d);
}

String inisial(String nama) {
  final p = nama.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (p.isEmpty) return '?';
  if (p.length == 1) return p.first.substring(0, min(2, p.first.length)).toUpperCase();
  return (p[0][0] + p[1][0]).toUpperCase();
}

final _rnd = Random.secure();
String newId([String prefix = 'id']) {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final s = List.generate(12, (_) => chars[_rnd.nextInt(chars.length)]).join();
  return '$prefix-${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}$s';
}

String kodePesanan() => 'BK-${20000 + _rnd.nextInt(79999)}';
String kodeTrx() => 'TRX-${1000 + _rnd.nextInt(8999)}';
String nomorResi() => List.generate(3, (_) => (1000 + _rnd.nextInt(8999)).toString()).join(' ');

/// Mengubah teks "Rp385.000" / "385000" menjadi angka.
int parseRupiah(String s) => int.tryParse(s.replaceAll(RegExp(r'\D'), '')) ?? 0;

bool emailValid(String s) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s.trim());
