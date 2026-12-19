// Penyimpanan kunci-nilai sederhana: file di Android/iOS, localStorage di web.
export 'kv/kv_memory.dart' if (dart.library.io) 'kv/kv_io.dart' if (dart.library.js_interop) 'kv/kv_web.dart';
