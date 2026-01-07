// Conditional web URL strategy helper. On web, uses path URL strategy; elsewhere it's a no-op.

// On non-web platforms, provide a stub that does nothing.
// ignore: avoid_web_libraries_in_flutter
export 'web_url_strategy_stub.dart' if (dart.library.html) 'web_url_strategy_web.dart';


