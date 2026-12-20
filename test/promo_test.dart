import 'package:batikkita/data/app_state.dart';
import 'package:batikkita/data/backend.dart';
import 'package:batikkita/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'shots_test.dart' show loadFonts;

void main() {
  testWidgets('Banner promo bergeser sendiri tiap 4 detik', (t) async {
    t.view.physicalSize = const Size(390, 2400);
    t.view.devicePixelRatio = 1;
    final s = AppState(LocalBackend());
    await t.runAsync(() async {
      await loadFonts();
      await s.init();
    });
    s.finishOnboarding();
    await t.pumpWidget(ChangeNotifierProvider.value(value: s, child: const BatikKitaApp()));
    await t.pump(const Duration(milliseconds: 500));
    bool shown(String txt) => find.text(txt).hitTestable().evaluate().isNotEmpty;
    expect(shown('POTONGAN 10%\nKAIN TULIS MADURA'), isTrue);
    await t.pump(const Duration(seconds: 4));
    await t.pump(const Duration(milliseconds: 500));
    expect(shown('GRATIS ONGKIR\nDARI UMKM SEKITAR'), isTrue);
    await t.pump(const Duration(seconds: 4));
    await t.pump(const Duration(milliseconds: 500));
    expect(shown('KENALI MOTIF\nSEBELUM MEMBELI'), isTrue);
    await t.pump(const Duration(seconds: 4));
    await t.pump(const Duration(milliseconds: 500));
    expect(shown('POTONGAN 10%\nKAIN TULIS MADURA'), isTrue);
  });
}
