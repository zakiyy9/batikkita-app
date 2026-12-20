import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/app_state.dart';
import 'data/backend.dart';
import 'data/kv_store.dart' show SessionFlag;
import 'screens/buyer_home.dart';
import 'screens/seller.dart';
import 'screens/start.dart';
import 'theme/app_theme.dart';

/// Diisi saat build: --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
/// Bila kosong, aplikasi berjalan dalam mode demo (data tersimpan di perangkat).
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Backend createBackend() => (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty)
    ? SupabaseBackend(url: supabaseUrl.replaceAll(RegExp(r'/+$'), ''), anonKey: supabaseAnonKey)
    : LocalBackend();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(createBackend())..init();
  runApp(ChangeNotifierProvider.value(value: state, child: const BatikKitaApp()));
}

class BatikKitaApp extends StatelessWidget {
  const BatikKitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select<AppState, ThemeMode>((s) => s.themeMode);
    return MaterialApp(
      title: 'Batik Kita',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(BK.light),
      darkTheme: buildTheme(BK.dark),
      themeMode: mode,
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        SystemChrome.setSystemUIOverlayStyle(dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark);
        return child!;
      },
      home: const RootGate(),
    );
  }
}

class RootGate extends StatefulWidget {
  const RootGate({super.key});
  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  // Saat refresh di sesi yang sama, intro dilewati agar tetap di halaman terakhir.
  bool introDone = SessionFlag.get('masuk');
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    // Sesuai alur Figma: tiap aplikasi dibuka tampil S01 Pembuka lalu P01 Splash.
    if (!introDone || !s.ready) return IntroScreen(onDone: () => setState(() => introDone = true));
    if (!s.onboarded) return const OnboardingScreen();
    if (s.mode == 'penjual' && s.isSeller) return const SellerShell();
    return const BuyerShell();
  }
}
