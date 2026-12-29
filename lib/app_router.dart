import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/artist_profile_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lyric_player_screen.dart';
import 'screens/search_screen.dart';
import 'services/lyricly_repository.dart';
import 'theme/app_theme.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        final location = state.uri.path;
        final isPlayer = location.startsWith('/lyricPlayer');
        final p = context.palette;

        return Scaffold(
          body: child,
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: p.navBg,
              border: Border(top: BorderSide(color: p.border)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 62,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _NavTabButton(
                      icon: Icons.home_rounded,
                      label: 'Home',
                      isSelected: !isPlayer,
                      onTap: () => context.go('/'),
                    ),
                    _NavTabButton(
                      icon: Icons.lyrics_rounded,
                      label: 'Player',
                      isSelected: isPlayer,
                      onTap: () {
                        final lastId = CatalogScope.of(context).lastSongId;
                        context.go('/lyricPlayer?songId=$lastId');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/lyricPlayer',
          builder: (context, state) {
            final songId = state.uri.queryParameters['songId'] ??
                state.uri.queryParameters['somgId'];
            return LyricPlayerScreen(songId: songId);
          },
        ),
      ],
    ),
    GoRoute(
      path: '/artistProfile',
      builder: (context, state) {
        final artistId = state.uri.queryParameters['artistId'];
        return ArtistProfileScreen(artistId: artistId);
      },
    ),
    GoRoute(
      path: '/search',
      builder: (context, state) => const SearchScreen(),
    ),
  ],
);

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = isSelected ? p.accent : p.textMuted;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? p.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: fg),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
