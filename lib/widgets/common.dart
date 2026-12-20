import 'dart:math';

import 'package:material_ui/material_ui.dart' hide Icons;
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../util/format.dart';
import '../theme/icons.dart';

AppState st(BuildContext c) => c.read<AppState>();

void toast(BuildContext context, String msg) {
  final m = ScaffoldMessenger.maybeOf(context);
  m?.hideCurrentSnackBar();
  m?.showSnackBar(SnackBar(content: Text(msg), duration: const Duration(milliseconds: 1800)));
}

Future<T?> push<T>(BuildContext context, Widget page) => Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

Future<void> guard(BuildContext context, Future<void> Function() f, {String? ok}) async {
  try {
    await f();
    if (ok != null && context.mounted) toast(context, ok);
  } catch (e) {
    if (context.mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
  }
}

class BkImage extends StatelessWidget {
  const BkImage(this.name, {super.key, this.fit = BoxFit.cover, this.radius = 0, this.width, this.height});
  final String name;
  final BoxFit fit;
  final double radius;
  final double? width;
  final double? height;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    Widget ph = Container(width: width, height: height, color: c.card2, child: Icon(Icons.image_outlined, color: c.text2));
    Widget img;
    if (name.isEmpty) {
      img = ph;
    } else if (name.startsWith('http')) {
      img = Image.network(name, fit: fit, width: width, height: height, errorBuilder: (_, _, _) => ph);
    } else {
      img = Image.asset('assets/img/$name.jpg', fit: fit, width: width, height: height, errorBuilder: (_, _, _) => ph);
    }
    return radius == 0 ? img : ClipRRect(borderRadius: BorderRadius.circular(radius), child: img);
  }
}

enum BtnKind { primary, outline, navy, danger, ghost }

class Btn extends StatelessWidget {
  const Btn(this.label, {super.key, this.onTap, this.kind = BtnKind.primary, this.icon, this.expand = true, this.busy = false, this.height = 52});
  final String label;
  final VoidCallback? onTap;
  final BtnKind kind;
  final IconData? icon;
  final bool expand;
  final bool busy;
  final double height;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final disabled = onTap == null || busy;
    final (bg, fg, border) = switch (kind) {
      BtnKind.primary => (c.primary, c.onPrimary, Colors.transparent),
      BtnKind.navy => (c.navy, c.onNavy, Colors.transparent),
      BtnKind.outline => (Colors.transparent, c.text, c.borderStrong),
      BtnKind.danger => (Colors.transparent, c.red, c.red.withValues(alpha: 0.5)),
      BtnKind.ghost => (c.card2, c.text, Colors.transparent),
    };
    return Opacity(
      opacity: disabled && !busy ? 0.45 : 1,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: border, width: 1.3)),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          onTap: disabled ? null : onTap,
          child: SizedBox(
            height: height,
            width: expand ? double.infinity : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                if (busy)
                  SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
                else ...[
                  if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 8)],
                  Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(label.toUpperCase(), maxLines: 1, style: TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: 1.2, color: fg)))),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class BkChip extends StatelessWidget {
  const BkChip(this.label, {super.key, this.selected = false, this.onTap, this.disabled = false, this.icon});
  final String label;
  final bool selected;
  final bool disabled;
  final VoidCallback? onTap;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Opacity(
      opacity: disabled ? 0.35 : 1,
      child: Material(
        color: selected ? c.navy : Colors.transparent,
        shape: StadiumBorder(side: BorderSide(color: selected ? c.navy : c.borderStrong)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: disabled ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, size: 16, color: selected ? c.onNavy : c.text), const SizedBox(width: 6)],
                Text(label, style: TextStyle(fontFamily: kFont, fontSize: 14, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? c.onNavy : c.text)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class CardBox extends StatelessWidget {
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.color, this.radius = 20, this.border = true});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  final double radius;
  final bool border;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Material(
      color: color ?? c.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius), side: border ? BorderSide(color: c.border) : BorderSide.none),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.action, this.onAction, this.top = 24});
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final double top;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: top, bottom: 10),
        child: Row(children: [
          Expanded(child: Text(text.toUpperCase(), style: context.tt.labelMedium)),
          if (action != null)
            InkWell(onTap: onAction, child: Padding(padding: const EdgeInsets.all(6), child: Text(action!, style: context.tt.titleSmall))),
        ]),
      );
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key, this.plain = false});
  final String text;
  /// true = huruf Montserrat tebal (judul tab penjual di Figma), false = Anton kapital.
  final bool plain;
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: Transform.translate(
          offset: const Offset(-8, 0),
          child: Glass(
            radius: 20,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 7),
              child: plain
                  ? Text(text, style: TextStyle(fontFamily: kFont, fontSize: 20, height: 1.35, fontWeight: FontWeight.w700, color: context.bk.text))
                  : Text(text.toUpperCase(), style: context.tt.displaySmall!.copyWith(fontSize: 24, height: 1.1)),
            ),
          ),
        ),
      );
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color, this.fg});
  final String text;
  final Color? color;
  final Color? fg;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color ?? context.bk.navy, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(fontFamily: kFont, fontSize: 12, fontWeight: FontWeight.w700, color: fg ?? context.bk.onNavy)),
      );
}

String stokLabel(int s) => s <= 0 ? 'Habis' : (s <= 3 ? 'Sisa $s' : 'Stok $s');

class StarRow extends StatelessWidget {
  const StarRow(this.rating, {super.key, this.size = 14});
  final double rating;
  final double size;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 1; i <= 5; i++) Icon(i <= rating.round() ? Icons.star_rounded : Icons.star_outline_rounded, size: size, color: context.bk.text),
      ]);
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, this.image = '', this.nama = '', this.size = 44});
  final String image;
  final String nama;
  final double size;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    if (image.isNotEmpty) return ClipOval(child: BkImage(image, width: size, height: size));
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: nama.isEmpty ? c.highlight : c.navy, shape: BoxShape.circle),
      child: nama.isEmpty
          ? Icon(Icons.person_outline, color: c.onHighlight, size: size * 0.5)
          : Text(inisial(nama), style: TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700, fontSize: size * 0.34, color: c.onNavy)),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.body = '', this.action, this.onAction});
  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 72, height: 72, decoration: BoxDecoration(color: context.bk.card2, shape: BoxShape.circle), child: Icon(icon, size: 32, color: context.bk.text2)),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: context.tt.titleLarge),
            if (body.isNotEmpty) ...[const SizedBox(height: 6), Text(body, textAlign: TextAlign.center, style: context.tt.bodySmall)],
            if (action != null) ...[const SizedBox(height: 20), Btn(action!, onTap: onAction)],
          ]),
        ),
      );
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap, this.onAdd});
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onAdd;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final c = context.bk;
    final p = product;
    final harga = s.hargaOf(p);
    final habis = p.stok <= 0;
    final promo = s.promoOf(p);
    final baru = DateTime.now().difference(p.dibuat).inDays < 30 && p.terjual < 20;
    final fav = s.favorites.contains(p.id);
    const white = Color(0xFFF2F1EC);
    Widget chip(Widget child) => Container(
          height: 21,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: const Color(0xCC090909), borderRadius: BorderRadius.circular(10)),
          child: child,
        );
    const chipText = TextStyle(fontFamily: kFont, fontSize: 11, fontWeight: FontWeight.w600, color: white);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AspectRatio(
          aspectRatio: 164 / 205,
          child: Stack(fit: StackFit.expand, children: [
            BkImage(p.gambarUtama, radius: 14),
            if (habis) Container(decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14)), alignment: Alignment.center, child: chip(const Text('Stok habis', style: chipText))),
            if (promo != null)
              Positioned(left: 8, top: 8, child: Container(height: 21, padding: const EdgeInsets.symmetric(horizontal: 8), alignment: Alignment.center, decoration: BoxDecoration(color: c.red, borderRadius: BorderRadius.circular(10)), child: Text(promo.label, style: chipText)))
            else if (baru)
              Positioned(left: 8, top: 8, child: chip(const Text('Baru', style: chipText))),
            Positioned(
              left: 8,
              bottom: 8,
              child: chip(Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.star_rounded, size: 13, color: white),
                const SizedBox(width: 4),
                Text('${s.ratingOf(p).toStringAsFixed(1).replaceAll('.', ',')} (${s.ulasanOf(p)})', style: chipText),
              ])),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: GestureDetector(
                onTap: () => s.user == null ? toast(context, 'Masuk dulu untuk menyimpan favorit') : s.toggleFavorite(p.id),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(color: Color(0x99090909), shape: BoxShape.circle),
                  child: Icon(fav ? Icons.favorite : Icons.favorite_border, size: 20, color: fav ? const Color(0xFFE5675C) : white),
                ),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(height: 36, child: Text(p.nama, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kFont, fontSize: 14, height: 1.25, fontWeight: FontWeight.w600, color: c.text))),
            const SizedBox(height: 2),
            Text('${p.kategoriLabel}  ·  ${p.meta.split('·').last.trim()}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kFont, fontSize: 12, height: 1.3, color: c.text2)),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(rupiah(harga), style: TextStyle(fontFamily: kFont, fontSize: 15, fontWeight: FontWeight.w700, color: c.text)),
                  if (harga != p.harga) Text(rupiah(p.harga), overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kFont, fontSize: 11, color: c.text2, decoration: TextDecoration.lineThrough)),
                ]),
              ),
              if (onAdd != null)
                GestureDetector(
                  onTap: habis ? () => toast(context, 'Stok habis') : onAdd,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: habis ? c.raised : c.navy, shape: BoxShape.circle),
                    child: Icon(Icons.add, size: 22, color: habis ? c.text2 : const Color(0xFFF2F1EC)),
                  ),
                ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products, required this.onOpen, this.onAdd});
  final List<Product> products;
  final void Function(Product) onOpen;
  final void Function(Product)? onAdd;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final cols = max(2, (box.maxWidth / 200).floor());
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 20, crossAxisSpacing: 14, childAspectRatio: 164 / 316),
          itemCount: products.length,
          itemBuilder: (_, i) => ProductCard(product: products[i], onTap: () => onOpen(products[i]), onAdd: onAdd == null ? null : () => onAdd!(products[i])),
        );
      });
}

class QtyStepper extends StatelessWidget {
  const QtyStepper({super.key, required this.value, required this.onMinus, required this.onPlus});
  final int value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    Widget b(IconData i, VoidCallback f) => InkWell(customBorder: const CircleBorder(), onTap: f, child: SizedBox(width: 40, height: 40, child: Icon(i, size: 20, color: c.text)));
    return Container(
      decoration: BoxDecoration(border: Border.all(color: c.borderStrong), borderRadius: BorderRadius.circular(22)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        b(Icons.remove, onMinus),
        SizedBox(width: 28, child: Text('$value', textAlign: TextAlign.center, style: context.tt.titleSmall)),
        b(Icons.add, onPlus),
      ]),
    );
  }
}

class KV extends StatelessWidget {
  const KV(this.k, this.v, {super.key, this.bold = false, this.vColor});
  final String k;
  final String v;
  final bool bold;
  final Color? vColor;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(k, style: bold ? context.tt.titleMedium : context.tt.bodyMedium!.copyWith(color: context.bk.text2))),
          Text(v, style: (bold ? context.tt.titleLarge : context.tt.titleSmall)!.copyWith(color: vColor)),
        ]),
      );
}

class MenuRow extends StatelessWidget {
  const MenuRow({super.key, required this.icon, required this.title, this.subtitle = '', this.onTap, this.trailing, this.danger = false});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool danger;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CardBox(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(12)), child: Icon(icon, size: 20, color: danger ? c.red : c.text)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: context.tt.titleSmall!.copyWith(color: danger ? c.red : null)),
              if (subtitle.isNotEmpty) Text(subtitle, style: context.tt.labelSmall),
            ]),
          ),
          trailing ?? Icon(Icons.chevron_right, color: c.text2),
        ]),
      ),
    );
  }
}

class Field extends StatelessWidget {
  const Field({super.key, required this.label, required this.controller, this.hint = '', this.keyboard, this.obscure = false, this.validator, this.maxLines = 1, this.icon, this.suffix, this.onChanged});
  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboard;
  final bool obscure;
  final String? Function(String?)? validator;
  final int maxLines;
  final IconData? icon;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.toUpperCase(), style: context.tt.labelMedium),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboard,
            obscureText: obscure,
            validator: validator,
            maxLines: maxLines,
            onChanged: onChanged,
            style: context.tt.bodyLarge,
            decoration: InputDecoration(hintText: hint, prefixIcon: icon == null ? null : Icon(icon, color: context.bk.text2), suffixIcon: suffix),
          ),
        ]),
      );
}

/// Kode QR tiruan untuk simulasi pembayaran.
class FakeQr extends StatelessWidget {
  const FakeQr(this.seed, {super.key, this.size = 200});
  final String seed;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: CustomPaint(size: Size.square(size), painter: _QrPainter(seed)),
      );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.seed);
  final String seed;
  @override
  void paint(Canvas canvas, Size size) {
    const n = 29;
    final cell = size.width / n;
    final p = Paint()..color = Colors.black;
    final r = Random(seed.hashCode);
    bool finder(int x, int y) {
      for (final (ox, oy) in [(0, 0), (n - 7, 0), (0, n - 7)]) {
        final dx = x - ox, dy = y - oy;
        if (dx >= 0 && dx < 7 && dy >= 0 && dy < 7) {
          return dx == 0 || dx == 6 || dy == 0 || dy == 6 || (dx >= 2 && dx <= 4 && dy >= 2 && dy <= 4);
        }
        if (dx >= -1 && dx <= 7 && dy >= -1 && dy <= 7) return false;
      }
      return r.nextBool();
    }

    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (finder(x, y)) canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell + 0.3, cell + 0.3), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter old) => old.seed != seed;
}

/// Grafik batang sederhana (omzet 7 hari).
class BarChart extends StatelessWidget {
  const BarChart({super.key, required this.values, required this.labels});
  final List<int> values;
  final List<String> labels;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final mx = values.fold<int>(0, max);
    return SizedBox(
      height: 150,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (var i = 0; i < values.length; i++)
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              if (values[i] > 0) Text(values[i] >= 1000000 ? '${(values[i] / 1000000).toStringAsFixed(1)}jt' : '${values[i] ~/ 1000}rb', style: context.tt.labelSmall!.copyWith(fontSize: 11)),
              const SizedBox(height: 4),
              Container(
                height: mx == 0 ? 4 : max(4, 100 * values[i] / mx),
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(color: i == values.length - 1 ? c.green : c.navy, borderRadius: BorderRadius.circular(6)),
              ),
              const SizedBox(height: 6),
              Text(labels[i], style: context.tt.labelSmall),
            ]),
          ),
      ]),
    );
  }
}

class Numpad extends StatelessWidget {
  const Numpad({super.key, required this.onKey});
  final void Function(String) onKey;
  @override
  Widget build(BuildContext context) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '000', '0', 'hapus'];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.4,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: [
        for (final k in keys)
          Material(
            color: context.bk.card2,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onKey(k),
              child: Center(child: k == 'hapus' ? Icon(Icons.backspace_outlined, color: context.bk.text) : Text(k, style: context.tt.titleLarge)),
            ),
          ),
      ],
    );
  }
}

/// Membungkus halaman agar tetap enak dibaca di layar lebar (web/tablet).
class Constrained extends StatelessWidget {
  const Constrained({super.key, required this.child, this.maxWidth = 560});
  final Widget child;
  final double maxWidth;
  @override
  Widget build(BuildContext context) => Align(alignment: Alignment.topCenter, heightFactor: 1, child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child));
}
