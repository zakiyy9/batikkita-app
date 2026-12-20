import 'package:batikkita/data/app_state.dart';
import 'package:batikkita/data/backend.dart';
import 'package:batikkita/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Aplikasi terbuka di layar pembuka', (tester) async {
    final state = AppState(LocalBackend());
    await tester.runAsync(state.init);
    await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: const BatikKitaApp()));
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Saya pembeli'.toUpperCase()), findsOneWidget);
  });
}
