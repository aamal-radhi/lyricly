import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/lyricly_models.dart';
import '../theme/app_theme.dart';

/// Circular Light / Dark theme toggle button matching the Lyric Player control bar.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);
    final p = context.palette;
    final isDark = controller.isDark;

    return Tooltip(
      message: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      child: Material(
        color: p.surfaceElevated,
        shape: CircleBorder(
          side: BorderSide(color: p.border),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: controller.toggle,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 18,
              color: p.accent,
            ),
          ),
        ),
      ),
    );
  }
}

/// Elevated glass-style card that uses the unified Lyric Player surface & border tokens.
class LyriclyCard extends StatelessWidget {
  const LyriclyCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.onTap,
    this.isActive = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final decoration = BoxDecoration(
      color: isActive ? p.accentSoft : p.surface,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: isActive ? p.accent.withValues(alpha: 0.7) : p.border,
        width: isActive ? 1.4 : 1,
      ),
      boxShadow: isDark
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ]
          : [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
    );

    if (onTap == null) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: decoration,
        padding: padding,
        child: child,
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Album cover artwork with a consistent neutral shadow across all cards.
class AlbumArtwork extends StatelessWidget {
  const AlbumArtwork({
    super.key,
    required this.song,
    this.size = 96,
    this.borderRadius = 16,
  });

  final Song song;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Color(song.accentHex);
    final secondary = Color(song.secondaryHex);

    final imageUrl = song.displayImageUrl;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, secondary],
        ),
        border: Border.all(
          color: p.border,
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.32)
                : const Color(0xFF0F172A).withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null
          ? Image.network(
              imageUrl,
              fit: BoxFit.cover,
              width: size,
              height: size,
              errorBuilder: (_, _, _) => _GradientArtworkFallback(
                song: song,
                size: size,
              ),
            )
          : _GradientArtworkFallback(song: song, size: size),
    );
  }
}

class _GradientArtworkFallback extends StatelessWidget {
  const _GradientArtworkFallback({required this.song, required this.size});

  final Song song;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          right: -size * 0.18,
          bottom: -size * 0.18,
          child: Container(
            width: size * 0.72,
            height: size * 0.72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(size * 0.12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                Icons.music_note_rounded,
                color: Colors.white.withValues(alpha: 0.9),
                size: size * 0.24,
              ),
              Text(
                song.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: (size * 0.13).clamp(10, 18),
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Compact pill chip used for metadata (ALBUM, YEAR, LYRICIST) and badges.
class MetaChip extends StatelessWidget {
  const MetaChip({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: p.surfaceElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.border),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label  ',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: p.accent,
              ),
            ),
            TextSpan(
              text: value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: p.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
