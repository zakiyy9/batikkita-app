import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

/// Token warna BatikKita, diambil dari Color Styles di Figma.
/// Mode gelap = desain asli; mode terang = turunan dengan kontras setara.
@immutable
class BK extends ThemeExtension<BK> {
  const BK({
    required this.bg,
    required this.card,
    required this.card2,
    required this.raised,
    required this.text,
    required this.text2,
    required this.border,
    required this.borderStrong,
    required this.navy,
    required this.onNavy,
    required this.green,
    required this.red,
    required this.primary,
    required this.onPrimary,
    required this.highlight,
    required this.onHighlight,
    required this.isDark,
    required this.glass,
    required this.glassBorder,
    required this.sheet,
    required this.bgTop,
    required this.bgBottom,
    required this.hint,
  });

  /// Lapisan kaca (tombol header, kolom cari, navigasi) seperti di Figma.
  final Color glass;
  final Color glassBorder;
  /// Latar lembar bawah & dialog (harus pekat).
  final Color sheet;
  final Color bgTop;
  final Color bgBottom;
  final Color hint;

  /// Latar halaman: gradasi biru gelap di atas → hitam (Figma P04).
  LinearGradient get bgGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [bgTop, bg, bgBottom],
        stops: const [0, 0.22, 1],
      );

  final Color bg;
  final Color card;
  final Color card2;
  final Color raised;
  final Color text;
  final Color text2;
  final Color border;
  final Color borderStrong;
  final Color navy;
  final Color onNavy;
  final Color green;
  final Color red;
  final Color primary;
  final Color onPrimary;
  final Color highlight;
  final Color onHighlight;
  final bool isDark;

  static const dark = BK(
    bg: Color(0xFF090909),
    card: Color(0x12FFFFFF),
    card2: Color(0x14FFFFFF),
    raised: Color(0x24FFFFFF),
    text: Color(0xFFF2F1EC),
    text2: Color(0xFFC2C1BC),
    border: Color(0x29FFFFFF),
    borderStrong: Color(0x38FFFFFF),
    navy: Color(0xFF24364B),
    onNavy: Color(0xFFF2F1EC),
    green: Color(0xFF48B889),
    red: Color(0xFFE5675C),
    primary: Color(0xFFF2F1EC),
    onPrimary: Color(0xFF090909),
    highlight: Color(0xFFE9E8E4),
    onHighlight: Color(0xFF090909),
    isDark: true,
    glass: Color(0x1AFFFFFF),
    glassBorder: Color(0x2EFFFFFF),
    sheet: Color(0xFF14181F),
    bgTop: Color(0xFF131C29),
    bgBottom: Color(0xFF0C1016),
    hint: Color(0xFFA9A9A6),
  );

  static const light = BK(
    bg: Color(0xFFF7F5F0),
    card: Color(0xFFFFFFFF),
    card2: Color(0xFFFFFFFF),
    raised: Color(0xFFE6E2D9),
    text: Color(0xFF141414),
    text2: Color(0xFF55534E),
    border: Color(0xFFDCD7CC),
    borderStrong: Color(0xFFC4BEB2),
    navy: Color(0xFF24364B),
    onNavy: Color(0xFFF2F1EC),
    green: Color(0xFF237A57),
    red: Color(0xFFB83E34),
    primary: Color(0xFF141414),
    onPrimary: Color(0xFFF7F5F0),
    highlight: Color(0xFF24364B),
    onHighlight: Color(0xFFF2F1EC),
    isDark: false,
    glass: Color(0xCCFFFFFF),
    glassBorder: Color(0x1A000000),
    sheet: Color(0xFFFFFFFF),
    bgTop: Color(0xFFE6EBF2),
    bgBottom: Color(0xFFF2F0EA),
    hint: Color(0xFF8A8780),
  );

  @override
  BK copyWith() => this;

  @override
  BK lerp(ThemeExtension<BK>? other, double t) =>
      (other is BK && t > 0.5) ? other : this;
}

extension BKContext on BuildContext {
  BK get bk => Theme.of(this).extension<BK>()!;
  TextTheme get tt => Theme.of(this).textTheme;
}

const kFont = 'Montserrat';
const kDisplay = 'Anton';

ThemeData buildTheme(BK c) {
  final base = c.isDark ? ThemeData.dark() : ThemeData.light();
  TextStyle m(double s, FontWeight w, Color col, {double? ls, double? h}) =>
      TextStyle(fontFamily: kFont, fontSize: s, fontWeight: w, color: col, letterSpacing: ls, height: h);
  final text = TextTheme(
    displayLarge: TextStyle(fontFamily: kDisplay, fontSize: 40, color: c.text, height: 1.05),
    displayMedium: TextStyle(fontFamily: kDisplay, fontSize: 30, color: c.text, height: 1.05),
    displaySmall: TextStyle(fontFamily: kDisplay, fontSize: 24, color: c.text, height: 1.1),
    headlineSmall: m(20, FontWeight.w600, c.text),
    titleLarge: m(18, FontWeight.w700, c.text),
    titleMedium: m(15, FontWeight.w600, c.text),
    titleSmall: m(14, FontWeight.w600, c.text),
    bodyLarge: m(15, FontWeight.w400, c.text, h: 1.45),
    bodyMedium: m(14, FontWeight.w400, c.text, h: 1.45),
    bodySmall: m(13, FontWeight.w400, c.text2, h: 1.4),
    labelLarge: m(14, FontWeight.w700, c.text, ls: 1.2),
    labelMedium: m(12, FontWeight.w700, c.text2, ls: 1.4),
    labelSmall: m(12, FontWeight.w500, c.text2),
  );
  return base.copyWith(
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: c.sheet,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: GradientPage(ZoomPageTransitionsBuilder()),
      TargetPlatform.iOS: GradientPage(CupertinoPageTransitionsBuilder()),
      TargetPlatform.macOS: GradientPage(CupertinoPageTransitionsBuilder()),
      TargetPlatform.windows: GradientPage(ZoomPageTransitionsBuilder()),
      TargetPlatform.linux: GradientPage(ZoomPageTransitionsBuilder()),
      TargetPlatform.fuchsia: GradientPage(ZoomPageTransitionsBuilder()),
    }),
    actionIconTheme: ActionIconThemeData(backButtonIconBuilder: (_) => const Icon(IconData(0xe06e, fontFamily: 'Lucide'), size: 24)),
    colorScheme: (c.isDark ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(
      primary: c.navy,
      onPrimary: c.onNavy,
      secondary: c.green,
      surface: c.sheet,
      onSurface: c.text,
      error: c.red,
    ),
    textTheme: text,
    extensions: [c],
    dividerColor: c.border,
    splashFactory: InkRipple.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: c.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: m(17, FontWeight.w700, c.text),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.sheet,
      modalBackgroundColor: c.sheet,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    dialogTheme: DialogThemeData(backgroundColor: c.sheet),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.highlight,
      contentTextStyle: m(14, FontWeight.w600, c.onHighlight),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card2,
      hintStyle: m(15, FontWeight.w400, c.hint),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.text, width: 1.4)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.red)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.red, width: 1.4)),
      errorStyle: m(12, FontWeight.w500, c.red),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: c.text, selectionColor: c.navy.withValues(alpha: 0.5)),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.text),
  );
}

/// Setiap halaman dilukis dengan gradasi latar, lalu memakai transisi bawaan platform.
class GradientPage extends PageTransitionsBuilder {
  const GradientPage(this.inner);
  final PageTransitionsBuilder inner;
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) =>
      inner.buildTransitions(route, context, animation, secondaryAnimation, DecoratedBox(decoration: BoxDecoration(gradient: context.bk.bgGradient), child: child));
}

/// Permukaan kaca buram (Figma: putih 10%, garis putih 18%, blur 24).
class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, this.radius = 22, this.blur = true, this.color, this.borderColor});
  final Widget child;
  final double radius;
  final bool blur;
  final Color? color;
  final Color? borderColor;
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final box = DecoratedBox(
      decoration: BoxDecoration(color: color ?? c.glass, borderRadius: BorderRadius.circular(radius), border: Border.all(color: borderColor ?? c.glassBorder)),
      child: child,
    );
    if (!blur) return box;
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12), child: box));
  }
}
