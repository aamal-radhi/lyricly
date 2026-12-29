import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../data/sample_catalog.dart';
import '../models/lyricly_models.dart';

class LyriclySupabaseConfig {
  static const url = 'https://zzygvbgceyhvpxsluawb.supabase.co';
  static const publishableKey =
      'sb_publishable_Ti8X4p-bRxlKw1mpsvdSeA_uJYkeGWk';
}

/// Fetches and caches live songs & artists from `public.SongDetailsView`.
class CatalogController extends ChangeNotifier {
  CatalogController() {
    _songs = List<Song>.from(SampleCatalog.songs);
    _artists = List<Artist>.from(SampleCatalog.artists);
  }

  late List<Song> _songs;
  late List<Artist> _artists;
  bool _isLoading = false;
  bool _isLive = false;
  String? _error;
  String _lastSongId = '1';

  List<Song> get songs => _songs;
  List<Artist> get artists => _artists;
  bool get isLoading => _isLoading;
  bool get isLive => _isLive;
  String? get error => _error;
  String get lastSongId => _lastSongId;

  void setLastSongId(String id) {
    if (_lastSongId == id || id.isEmpty) return;
    _lastSongId = id;
  }

  Song get featuredSong => _songs.firstWhere(
        (s) => s.isFeatured,
        orElse: () => _songs.first,
      );

  List<Song> get trendingSongs {
    final flagged = _songs.where((s) => s.isTrending).toList();
    return flagged.isNotEmpty
        ? flagged
        : _songs.where((s) => !s.isFeatured).toList();
  }

  List<Song> get recentSearchSongs {
    final flagged = _songs.where((s) => s.isRecentlySearched).toList();
    if (flagged.isNotEmpty) return flagged;
    return SampleCatalog.recentSearchSongIds.map(songById).toList();
  }

  Song songById(String? id) {
    if (id == null || id.isEmpty) {
      return _songs.firstWhere(
        (s) => s.id == '1',
        orElse: () => _songs.first,
      );
    }
    return _songs.firstWhere(
      (s) => s.id == id,
      orElse: () => _songs.first,
    );
  }

  Artist artistById(String? id) {
    if (id == null || id.isEmpty) return _artists.first;
    return _artists.firstWhere(
      (a) => a.id == id,
      orElse: () => _artists.first,
    );
  }

  List<Song> songsByArtist(String artistId) {
    return _songs.where((s) => s.artistId == artistId).toList();
  }

  Future<void> loadFromSupabase() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final uri = Uri.parse(
        '${LyriclySupabaseConfig.url}/rest/v1/SongDetailsView?select=*&order=songId.asc',
      );
      final response = await http.get(
        uri,
        headers: {
          'apikey': LyriclySupabaseConfig.publishableKey,
          'Authorization': 'Bearer ${LyriclySupabaseConfig.publishableKey}',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Supabase returned HTTP ${response.statusCode}');
      }

      final rawList = jsonDecode(response.body) as List<dynamic>;
      final parsedSongs = <Song>[];
      final artistMap = <String, Artist>{};

      const palettePairs = <(int, int)>[
        (0xFF4F46E5, 0xFF8B5CF6),
        (0xFF6366F1, 0xFFEC4899),
        (0xFF3B82F6, 0xFF6366F1),
        (0xFF0EA5E9, 0xFF6366F1),
        (0xFF7C3AED, 0xFF4F46E5),
        (0xFF4338CA, 0xFF60A5FA),
        (0xFF2563EB, 0xFF818CF8),
      ];

      for (int i = 0; i < rawList.length; i++) {
        final row = rawList[i] as Map<String, dynamic>;
        final songId = '${row['songId'] ?? i + 1}';
        final artistId = '${row['artistId'] ?? '1'}';
        final artistName =
            (row['artistNameEn'] as String?)?.trim().isNotEmpty == true
                ? (row['artistNameEn'] as String).trim()
                : 'Kadim Al Sahir';
        final colors = palettePairs[i % palettePairs.length];

        if (!artistMap.containsKey(artistId)) {
          final parts = artistName.split(' ');
          final initials = parts.length >= 2
              ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
              : artistName.substring(0, artistName.length >= 2 ? 2 : 1).toUpperCase();
          artistMap[artistId] = Artist(
            id: artistId,
            name: artistName,
            bio: (row['artistBioEn'] as String?)?.trim().isNotEmpty == true
                ? (row['artistBioEn'] as String).trim()
                : 'A legendary Iraqi singer, composer, and songwriter.',
            trendingRank: '#12 Trending',
            initials: initials,
            origin: 'Mosul, Iraq',
            avatarUrl: row['artistAvatarUrl'] as String?,
          );
        }

        final sections = _parseSections(row['lyrics']);
        final releaseDate = row['releaseDate'] as String?;
        final year = releaseDate != null && releaseDate.length >= 4
            ? (int.tryParse(releaseDate.substring(0, 4)) ?? 1997)
            : 1997;
        final computedDuration = sections.isNotEmpty
            ? sections.last.endSeconds + 12
            : ((row['duration'] as int?) ?? 260);

        parsedSongs.add(
          Song(
            id: songId,
            title: (row['songTitleArRo'] as String?)?.trim().isNotEmpty == true
                ? (row['songTitleArRo'] as String).trim()
                : (row['songTitleEn'] as String? ?? 'Untitled'),
            englishTitle: (row['songTitleEn'] as String?)?.trim() ?? '',
            artistId: artistId,
            artistName: artistName,
            album: (row['albumTitleArRo'] as String?)?.trim().isNotEmpty == true
                ? (row['albumTitleArRo'] as String).trim()
                : ((row['albumTitleEn'] as String?)?.trim() ?? 'Single'),
            year: year,
            lyricist: (row['lyricistNameEn'] as String?)?.trim().isNotEmpty == true
                ? (row['lyricistNameEn'] as String).trim()
                : 'Unknown',
            durationSeconds:
                (row['duration'] as int?) != null && (row['duration'] as int) > 0
                    ? row['duration'] as int
                    : computedDuration,
            accentHex: colors.$1,
            secondaryHex: colors.$2,
            youtubeId: _extractYoutubeId(row['audioUrl'] as String?) ?? '',
            sections: sections,
            imageUrl: row['imageUrl'] as String?,
            coverImageUrl: row['coverImageUrl'] as String?,
            audioUrl: row['audioUrl'] as String?,
            isFeatured: row['isFeatured'] == true,
            isTrending: row['isTrending'] == true,
            isRecentlySearched: row['isRecentlySearched'] == true,
          ),
        );
      }

      if (parsedSongs.isNotEmpty) {
        _songs = parsedSongs;
        _artists = artistMap.values.toList();
        _isLive = true;
      }
    } catch (e) {
      _error = e.toString();
      // Keep SampleCatalog fallback so the app remains usable offline.
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  static List<LyricSection> _parseSections(dynamic rawLyrics) {
    if (rawLyrics is! List) return const [];
    final sections = <LyricSection>[];
    for (int i = 0; i < rawLyrics.length; i++) {
      final sec = rawLyrics[i];
      if (sec is! Map<String, dynamic>) continue;
      final rawLines = sec['lines'];
      final lines = <LyricLine>[];
      if (rawLines is List) {
        for (final l in rawLines) {
          if (l is! Map<String, dynamic>) continue;
          lines.add(
            LyricLine(
              arabic: (l['arabic'] as String?) ?? '',
              romanization: (l['romanization'] as String?) ?? '',
              english: (l['english'] as String?) ?? '',
            ),
          );
        }
      }
      sections.add(
        LyricSection(
          number: (sec['sectionNumber'] as int?) ?? (i + 1),
          startSeconds: parseTimeToSeconds(sec['startTime'] as String?),
          endSeconds: parseTimeToSeconds(sec['endTime'] as String?),
          lines: lines,
        ),
      );
    }
    sections.sort((a, b) => a.startSeconds.compareTo(b.startSeconds));
    return sections;
  }

  static String? _extractYoutubeId(String? url) {
    if (url == null) return null;
    final trimmed = url.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    final host = uri.host.toLowerCase();
    String? candidate;
    if (host.contains('youtu.be') && uri.pathSegments.isNotEmpty) {
      candidate = uri.pathSegments.first;
    } else if (uri.queryParameters['v'] != null &&
        uri.queryParameters['v']!.isNotEmpty) {
      candidate = uri.queryParameters['v'];
    } else if (uri.pathSegments.length >= 2 &&
        (uri.pathSegments.first == 'embed' ||
            uri.pathSegments.first == 'shorts' ||
            uri.pathSegments.first == 'live')) {
      candidate = uri.pathSegments[1];
    }
    if (candidate == null) return null;
    final clean = candidate.trim();
    return RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(clean) ? clean : null;
  }
}

class CatalogScope extends InheritedNotifier<CatalogController> {
  const CatalogScope({
    super.key,
    required CatalogController controller,
    required super.child,
  }) : super(notifier: controller);

  static CatalogController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CatalogScope>();
    assert(scope != null, 'CatalogScope not found in widget tree.');
    return scope!.notifier!;
  }
}
