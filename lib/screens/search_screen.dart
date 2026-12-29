import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/lyricly_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final catalog = CatalogScope.of(context);
    final q = _query.trim().toLowerCase();
    final results = catalog.songs.where((s) {
      if (q.isEmpty) return true;
      return s.title.toLowerCase().contains(q) ||
          s.englishTitle.toLowerCase().contains(q) ||
          s.artistName.toLowerCase().contains(q) ||
          s.album.toLowerCase().contains(q) ||
          s.lyricist.toLowerCase().contains(q);
    }).toList();

    return AmbientBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          toolbarHeight: 58,
          titleSpacing: 4,
          title: Container(
            height: 40,
            decoration: BoxDecoration(
              color: p.surfaceElevated,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: p.border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 18, color: p.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: p.textPrimary,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Search songs, albums, lyricists...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: p.textSecondary,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ),
                if (_query.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear search',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                    icon: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: p.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          actions: const [
            SizedBox(width: 8),
            ThemeToggleButton(),
            SizedBox(width: 14),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              itemCount: results.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final song = results[index];
                return LyriclyCard(
                  borderRadius: 18,
                  padding: const EdgeInsets.all(12),
                  onTap: () => context.push('/lyricPlayer?songId=${song.id}'),
                  child: Row(
                    children: [
                      AlbumArtwork(song: song, size: 52, borderRadius: 12),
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
                            Text(
                              '${song.englishTitle}  •  ${song.artistName}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: p.textMuted),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
