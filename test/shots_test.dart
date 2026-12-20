// Render layar ke PNG untuk dibandingkan dengan Figma: flutter test test/shots_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:batikkita/data/app_state.dart';
import 'package:batikkita/data/backend.dart';
import 'package:batikkita/main.dart';
import 'package:batikkita/screens/buyer_home.dart';
import 'package:batikkita/screens/product.dart';
import 'package:batikkita/screens/seller.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<void> loadFonts() async {
  Future<ByteData> f(String p) async => ByteData.view((await File(p).readAsBytes()).buffer);
  final mont = FontLoader('Montserrat');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    mont.addFont(f('assets/fonts/Montserrat-$w.ttf'));
  }
  await mont.load();
  await (FontLoader('Lucide')..addFont(f('assets/fonts/Lucide.ttf'))).load();
  await (FontLoader('Anton')..addFont(f('assets/fonts/Anton-Regular.ttf'))).load();
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? '/home/claude/sdk/flutter';
  await (FontLoader('MaterialIcons')..addFont(f('$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'))).load();
}

final key = GlobalKey();
const only = String.fromEnvironment('SHOT');

Future<void> snap(WidgetTester t, String name) async {
  await t.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await t.pump(const Duration(milliseconds: 400));
  await t.pump(const Duration(milliseconds: 400));
  final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final bytes = await t.runAsync(() async {
    final img = await ro.toImage(pixelRatio: 1);
    return (await img.toByteData(format: ui.ImageByteFormat.png))!;
  });
  File('test/shots/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

Future<AppState> boot(WidgetTester t, {String? login, String mode = 'pembeli', ThemeMode theme = ThemeMode.dark, bool noOnboard = false}) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  t.view.padding = const FakeViewPadding(top: 47, bottom: 34);
  t.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
  final s = AppState(LocalBackend());
  await t.runAsync(() async {
    await loadFonts();
    await s.init();
    if (!noOnboard) s.finishOnboarding();
    if (login != null) await s.signIn(login, 'batik123');
    s.setMode(mode);
    if (!noOnboard) s.finishOnboarding();
    s.setTheme(theme);
  });
  await t.pumpWidget(RepaintBoundary(key: key, child: ChangeNotifierProvider.value(value: s, child: const BatikKitaApp())));
  await t.pump(const Duration(milliseconds: 1700));
  await t.pump(const Duration(milliseconds: 500));
  return s;
}

void main() {
  testWidgets('S01 intro + P01', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    final s = AppState(LocalBackend());
    await t.runAsync(() async {
      await loadFonts();
      await s.init();
    });
    await t.pumpWidget(RepaintBoundary(key: key, child: ChangeNotifierProvider.value(value: s, child: const BatikKitaApp())));
    await t.pump(const Duration(milliseconds: 1200));
    await snap(t, 'S01');
    await t.pump(const Duration(milliseconds: 1000));
    await snap(t, 'P01');
  });
  testWidgets('P01 saat sudah login (buka ulang)', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    final s = AppState(LocalBackend());
    await t.runAsync(() async {
      await loadFonts();
      await s.init();
      await s.signIn('rifki@batikkita.id', 'batik123');
      s.onboarded = false; // seperti aplikasi dibuka ulang
    });
    await t.pumpWidget(RepaintBoundary(key: key, child: ChangeNotifierProvider.value(value: s, child: const BatikKitaApp())));
    await t.pump(const Duration(milliseconds: 1700));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('SAYA PEMBELI'), findsOneWidget);
    await snap(t, 'P01login');
    await t.tap(find.text('SAYA PEMBELI'));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Beranda'), findsOneWidget);
  });
  testWidgets('P04 beranda', (t) async {
    await boot(t);
    await snap(t, 'P04');
    await t.drag(find.byType(CustomScrollView).first, const Offset(0, -760));
    await snap(t, 'P04b');
    await t.drag(find.byType(CustomScrollView).first, const Offset(0, -760));
    await snap(t, 'P04c');
  });
  testWidgets('P04 terang', (t) async {
    await boot(t, theme: ThemeMode.light);
    await snap(t, 'P04L');
  });
  testWidgets('P07 belanja', (t) async {
    await boot(t);
    BuyerShell.tab.value = 1;
    await t.pump();
    await snap(t, 'P07');
    BuyerShell.tab.value = 0;
  });
  testWidgets('P13 detail', (t) async {
    await boot(t);
    final nav = t.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute(builder: (_) => const ProductDetailScreen(productId: 'prd-01')));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await snap(t, 'P13');
  });
  testWidgets('P15 keranjang', (t) async {
    final s = await boot(t, login: 'rifki@batikkita.id');
    s.addToCart(s.productById('prd-03')!);
    s.addToCart(s.productById('prd-01')!, ukuran: 'M');
    BuyerShell.tab.value = 2;
    await t.pump();
    await snap(t, 'P15');
    BuyerShell.tab.value = 4;
    await t.pump();
    await snap(t, 'P28');
    BuyerShell.tab.value = 0;
  });
  testWidgets('J01 toko', (t) async {
    await boot(t, login: 'zaki@batikkita.id', mode: 'penjual');
    await snap(t, 'J01');
    SellerShell.tab.value = 2;
    await t.pump();
    await snap(t, 'J08');
    SellerShell.tab.value = 0;
  });
}
