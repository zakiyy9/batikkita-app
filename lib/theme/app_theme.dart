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
  });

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
    card: Color(0xFF141414),
    card2: Color(0xFF1B1B1B),
    raised: Color(0xFF242424),
    text: Color(0xFFF2F1EC),
    text2: Color(0xFFC2C1BC),
    border: Color(0xFF303030),
    borderStrong: Color(0xFF3A3A3A),
    navy: Color(0xFF24364B),
    onNavy: Color(0xFFF2F1EC),
    green: Color(0xFF48B889),
    red: Color(0xFFE5675C),
    primary: Color(0xFFF2F1EC),
    onPrimary: Color(0xFF090909),
    highlight: Color(0xFFE9E8E4),
    onHighlight: Color(0xFF090909),
    isDark: true,
  );

  static const light = BK(
    bg: Color(0xFFF7F5F0),
    card: Color(0xFFFFFFFF),
    card2: Color(0xFFEFECE5),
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
    scaffoldBackgroundColor: c.bg,
    canvasColor: c.bg,
    colorScheme: (c.isDark ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(
      primary: c.navy,
      onPrimary: c.onNavy,
      secondary: c.green,
      surface: c.card,
      onSurface: c.text,
      error: c.red,
    ),
    textTheme: text,
    extensions: [c],
    dividerColor: c.border,
    splashFactory: InkRipple.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      foregroundColor: c.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: m(17, FontWeight.w700, c.text),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.card,
      modalBackgroundColor: c.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    dialogTheme: DialogThemeData(backgroundColor: c.card),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.highlight,
      contentTextStyle: m(14, FontWeight.w600, c.onHighlight),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card2,
      hintStyle: m(15, FontWeight.w400, c.text2),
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
