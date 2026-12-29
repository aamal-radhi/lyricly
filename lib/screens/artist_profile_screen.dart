import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/lyricly_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ArtistProfileScreen extends StatelessWidget {
  const ArtistProfileScreen({super.key, this.artistId});

  final String? artistId;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final catalog = CatalogScope.of(context);
    final artist = catalog.artistById(artistId);
    final tracks = catalog.songsByArtist(artist.id);
    final size = MediaQuery.sizeOf(context);
    final isShortLandscape = size.width >= 560 && size.height < 500;

    final avatarSize = isShortLandscape ? 72.0 : 112.0;
    final avatarWidget = Container(
      width: avatarSize,
      height: avatarSize,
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
          color: p.accent.withValues(alpha: 0.6),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: p.accent.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        artist.initials,
        style: GoogleFonts.plusJakartaSans(
          fontSize: isShortLandscape ? 24 : 34,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );

    final badgeWidget = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: p.accentSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: p.accent.withValues(alpha: 0.45),
        ),
      ),
      child: Text(
        artist.trendingRank,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: p.accent,
        ),
      ),
    );

    return AmbientBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          toolbarHeight: isShortLandscape ? 46 : 56,
          title: Text(artist.name),
          actions: const [
            ThemeToggleButton(),
            SizedBox(width: 16),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                isShortLandscape ? 8 : 12,
                20,
                28,
              ),
              children: [
                LyriclyCard(
                  borderRadius: isShortLandscape ? 20 : 24,
                  padding: EdgeInsets.all(isShortLandscape ? 16 : 24),
                  child: isShortLandscape
                      ? Row(
                          children: [
                            avatarWidget,
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          artist.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.3,
                                            color: p.textPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      badgeWidget,
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    artist.bio,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      height: 1.4,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            avatarWidget,
                            const SizedBox(height: 14),
                            badgeWidget,
                            const SizedBox(height: 14),
                            Text(
                              artist.name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              artist.bio,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                height: 1.5,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                ),
                SizedBox(height: isShortLandscape ? 18 : 28),
                Text(
                  'Popular Tracks',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: isShortLandscape ? 18 : 20,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                for (final song in tracks) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LyriclyCard(
                      borderRadius: 18,
                      padding: const EdgeInsets.all(12),
                      onTap: () =>
                          context.push('/lyricPlayer?songId=${song.id}'),
                      child: Row(
                        children: [
                          AlbumArtwork(
                            song: song,
                            size: 56,
                            borderRadius: 12,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  song.title,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: p.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${song.album}  •  ${song.year}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: p.accentSoft,
                            ),
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: p.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
