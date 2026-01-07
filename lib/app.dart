// lib/app.dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:firebase_core/firebase_core.dart';
import 'package:artifix_app/app_router.dart';
import 'firebase_options.dart';

class ArtifixApp extends StatefulWidget {
  const ArtifixApp({super.key});

  @override
  State<ArtifixApp> createState() => _ArtifixAppState();
}

class _ArtifixAppState extends State<ArtifixApp> {
  bool _ready = false;
  String? _error;
  _AppThemeVariant _variant = _AppThemeVariant.nordic; // default

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      if (!mounted) return;
      setState(() => _ready = true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return MaterialApp(home: Scaffold(body: Center(child: Text('Fel: $_error'))));
    }
    if (!_ready) {
      return const MaterialApp(home: Scaffold(body: Center(child: CircularProgressIndicator())));
    }
    final ThemeData theme = _variant == _AppThemeVariant.nordic
        ? _buildNordicTheme()
        : _buildWarmTheme();

    return MaterialApp.router(
      routerConfig: AppRouter.router, // <-- VIKTIGT
      debugShowCheckedModeBanner: false,
      theme: theme,
      builder: (context, child) {
        if (kReleaseMode) return child!;
        return Stack(
          children: [
            if (child != null) child,
            // Liten tema‑toggle i dev-läge
            Positioned(
              right: 12,
              top: 12,
              child: Opacity(
                opacity: 0.9,
                child: FloatingActionButton.small(
                  heroTag: 'theme_toggle',
                  onPressed: () {
                    setState(() {
                      _variant = _variant == _AppThemeVariant.nordic
                          ? _AppThemeVariant.warm
                          : _AppThemeVariant.nordic;
                    });
                  },
                  tooltip: 'Byt tema',
                  child: const Icon(Icons.color_lens),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

enum _AppThemeVariant { nordic, warm }

ThemeData _baseTheme() {
  return ThemeData(
    useMaterial3: true,
    visualDensity: VisualDensity.adaptivePlatformDensity,
  );
}

ThemeData _buildNordicTheme() {
  const Color primary = Color(0xFF2EB67D);
  const Color secondary = Color(0xFF2563EB);
  const Color background = Color(0xFFF8FAFC);
  const Color surface = Color(0xFFFFFFFF);
  const Color textPrimary = Color(0xFF0F172A);
  const Color divider = Color(0xFFE5E7EB);

  const ColorScheme scheme = ColorScheme.light(
    primary: primary,
    secondary: secondary,
    surface: surface,
    error: Color(0xFFEF4444),
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: textPrimary,
    onError: Colors.white,
  );

  return _baseTheme().copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    dividerColor: divider,
    cardTheme: CardThemeData(
      color: surface,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      foregroundColor: textPrimary,
      elevation: 0,
      centerTitle: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: primary, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      selectedColor: primary.withOpacity(0.15),
      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: textPrimary),
      titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: textPrimary),
      bodyMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: textPrimary),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: textPrimary),
    ),
  );
}

ThemeData _buildWarmTheme() {
  const Color primary = Color(0xFFEA580C);
  const Color secondary = Color(0xFF16A34A);
  const Color background = Color(0xFFFAF7F2);
  const Color surface = Color(0xFFFFFFFF);
  const Color textPrimary = Color(0xFF1F2937);
  const Color divider = Color(0xFFE5E7EB);

  const ColorScheme scheme = ColorScheme.light(
    primary: primary,
    secondary: secondary,
    surface: surface,
    error: Color(0xFFDC2626),
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: textPrimary,
    onError: Colors.white,
  );

  return _baseTheme().copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    dividerColor: divider,
    cardTheme: CardThemeData(
      color: surface,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      foregroundColor: textPrimary,
      elevation: 0,
      centerTitle: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: primary, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      selectedColor: primary.withOpacity(0.12),
      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: textPrimary),
      titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: textPrimary),
      bodyMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textPrimary),
      bodySmall: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textPrimary),
    ),
  );
}
