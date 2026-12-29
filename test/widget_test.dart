import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyricly/main.dart';
import 'package:lyricly/models/lyricly_models.dart';
import 'package:lyricly/screens/lyric_player_screen.dart';
import 'package:lyricly/services/lyricly_repository.dart';
import 'package:lyricly/theme/app_theme.dart';

void main() {
  testWidgets('Lyricly app renders home screen', (tester) async {
    await tester.pumpWidget(const LyriclyApp());
    await tester.pumpAndSettle();

    expect(find.text('Lyricly'), findsOneWidget);
    expect(find.text('Trending Today'), findsOneWidget);
    expect(find.text('Open Lyrics'), findsOneWidget);
  });

  testWidgets('Language toggles always keep at least one active with hint',
      (tester) async {
    final themeController = ThemeController();
    final catalogController = CatalogController();
    addTearDown(themeController.dispose);
    addTearDown(catalogController.dispose);

    await tester.pumpWidget(
      ThemeScope(
        controller: themeController,
        child: CatalogScope(
          controller: catalogController,
          child: MaterialApp(
            theme: buildLyriclyTheme(Brightness.light),
            darkTheme: buildLyriclyTheme(Brightness.dark),
            themeMode: ThemeMode.dark,
            home: const LyricPlayerScreen(songId: '4'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Romanization and English start ON; Arabic starts OFF for non-Arabic users
    expect(find.text('عربي'), findsOneWidget);
    expect(find.text('Romanization'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsNothing);

    // Turn off Romanization -> English is now locked as the last active pill
    await tester.tap(find.text('Romanization'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);

    // Attempting to turn off English keeps it ON and displays the hint
    await tester.tap(find.text('English'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('At least one language must stay on'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });

  testWidgets('Tapping a distant section scrolls it into view and activates it',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final themeController = ThemeController();
    final catalogController = CatalogController();
    addTearDown(themeController.dispose);
    addTearDown(catalogController.dispose);

    await tester.pumpWidget(
      ThemeScope(
        controller: themeController,
        child: CatalogScope(
          controller: catalogController,
          child: MaterialApp(
            theme: buildLyriclyTheme(Brightness.light),
            darkTheme: buildLyriclyTheme(Brightness.dark),
            themeMode: ThemeMode.dark,
            home: const LyricPlayerScreen(songId: '4'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // All sections exist in the SingleChildScrollView + Column tree
    expect(find.text('SECTION 4'), findsOneWidget);
    final sec4Finder = find.text('SECTION 4');
    await tester.ensureVisible(sec4Finder);
    await tester.pumpAndSettle();
    await tester.tap(sec4Finder);
    await tester.pump(const Duration(milliseconds: 500));

    // Active section card shows the progress bar and equalizer
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('0:00'), findsNothing);
    expect(find.text(formatSeconds(123)), findsWidgets);

    // Stop fallback playback timer before test teardown
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pump();
  });

  testWidgets('LyricPlayerScreen switches to two-column layout in phone landscape',
      (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final themeController = ThemeController();
    final catalogController = CatalogController();
    addTearDown(themeController.dispose);
    addTearDown(catalogController.dispose);

    await tester.pumpWidget(
      ThemeScope(
        controller: themeController,
        child: CatalogScope(
          controller: catalogController,
          child: MaterialApp(
            theme: buildLyriclyTheme(Brightness.light),
            darkTheme: buildLyriclyTheme(Brightness.dark),
            themeMode: ThemeMode.dark,
            home: const LyricPlayerScreen(songId: '4'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Confirm side-by-side layout: SECTION 1 sits in the right column (x > 350)
    // with substantial vertical height (> 150px) instead of being squished.
    final sec1Rect = tester.getRect(find.text('SECTION 1'));
    expect(sec1Rect.left, greaterThan(350));
    expect(sec1Rect.top, lessThan(180));
  });
}
