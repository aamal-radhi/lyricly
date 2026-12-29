import 'package:flutter/material.dart';

import 'app_router.dart';
import 'services/lyricly_repository.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const LyriclyApp());
}

class LyriclyApp extends StatefulWidget {
  const LyriclyApp({super.key});

  @override
  State<LyriclyApp> createState() => _LyriclyAppState();
}

class _LyriclyAppState extends State<LyriclyApp> {
  final _themeController = ThemeController();
  final _catalogController = CatalogController();

  @override
  void initState() {
    super.initState();
    _catalogController.loadFromSupabase();
  }

  @override
  void dispose() {
    _themeController.dispose();
    _catalogController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _themeController,
      child: CatalogScope(
        controller: _catalogController,
        child: ListenableBuilder(
          listenable: _themeController,
          builder: (context, _) {
            return MaterialApp.router(
              title: 'Lyricly',
              debugShowCheckedModeBanner: false,
              theme: buildLyriclyTheme(Brightness.light),
              darkTheme: buildLyriclyTheme(Brightness.dark),
              themeMode: _themeController.mode,
              routerConfig: appRouter,
            );
          },
        ),
      ),
    );
  }
}
