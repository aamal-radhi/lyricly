import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/sample_catalog.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final featured = SampleCatalog.featuredSong;
    final trending = SampleCatalog.songs.where((s) => !s.isFeatured).toList();
    final recentIds = SampleCatalog.recentSearchSongIds;
    final artist = SampleCatalog.artists.first;

    return AmbientBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.accent.withValues(alpha: 0.35)),
                ),
                child: Icon(Icons.graphic_eq_rounded, color: p.accent, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                'Lyricly',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: p.textPrimary,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Search songs',
              onPressed: () => context.push('/search'),
              icon: Icon(Icons.search_rounded, color: p.textPrimary),
            ),
            const SizedBox(width: 4),
            const ThemeToggleButton(),
            const SizedBox(width: 16),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                // Featured Hero Card
                LyriclyCard(
                  borderRadius: 24,
                  padding: const EdgeInsets.all(22),
                  onTap: () => context.push('/lyricPlayer?songId=${featured.id}'),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: p.accentSoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'FEATURED',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                  color: p.accent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              featured.title,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${featured.album}  •  ${featured.artistName}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: p.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              onPressed: () => context
                                  .push('/lyricPlayer?songId=${featured.id}'),
                              style: FilledButton.styleFrom(
                                backgroundColor: p.activePillBg,
                                foregroundColor: p.activePillFg,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 12,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              icon: const Icon(Icons.lyrics_rounded, size: 18),
                              label: Text(
                                'Open Lyrics',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      AlbumArtwork(song: featured, size: 116, borderRadius: 20),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Trending Today
                Text(
                  'Trending Today',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 214,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: trending.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final song = trending[index];
                      return SizedBox(
                        width: 158,
                        child: LyriclyCard(
                          borderRadius: 20,
                          padding: const EdgeInsets.all(12),
                          onTap: () =>
                              context.push('/lyricPlayer?songId=${song.id}'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AlbumArtwork(
                                song: song,
                                size: 132,
                                borderRadius: 14,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                song.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                song.artistName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),

                // Recent Searches
                Text(
                  'Recent Searches',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                for (final id in recentIds) ...[
                  Builder(
                    builder: (context) {
                      final song = SampleCatalog.songById(id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: LyriclyCard(
                          borderRadius: 999,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          onTap: () =>
                              context.push('/lyricPlayer?songId=${song.id}'),
                          child: Row(
                            children: [
                              Icon(Icons.history_rounded,
                                  size: 18, color: p.accent),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  song.title,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ),
                              Icon(Icons.arrow_forward_ios_rounded,
                                  size: 14, color: p.textMuted),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],

                const SizedBox(height: 22),

                // Featured Artists
                Text(
                  'Featured Artists',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () =>
                        context.push('/artistProfile?artistId=${artist.id}'),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF334155),
                                  Color(0xFF0F172A),
                                ],
                              ),
                              border: Border.all(
                                color: p.accent.withValues(alpha: 0.55),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: p.accent.withValues(alpha: 0.2),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              artist.initials,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            artist.name,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
