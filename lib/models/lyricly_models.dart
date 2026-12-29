class Artist {
  const Artist({
    required this.id,
    required this.name,
    required this.bio,
    required this.trendingRank,
    required this.initials,
    required this.origin,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String bio;
  final String trendingRank;
  final String initials;
  final String origin;
  final String? avatarUrl;
}

class LyricLine {
  const LyricLine({
    required this.arabic,
    required this.romanization,
    required this.english,
  });

  final String arabic;
  final String romanization;
  final String english;
}

class LyricSection {
  const LyricSection({
    required this.number,
    required this.startSeconds,
    required this.endSeconds,
    required this.lines,
  });

  final int number;
  final int startSeconds;
  final int endSeconds;
  final List<LyricLine> lines;

  String get timeRangeLabel =>
      '${formatSeconds(startSeconds)} – ${formatSeconds(endSeconds)}';
}

class Song {
  const Song({
    required this.id,
    required this.title,
    required this.englishTitle,
    required this.artistId,
    required this.artistName,
    required this.album,
    required this.year,
    required this.lyricist,
    required this.durationSeconds,
    required this.accentHex,
    required this.secondaryHex,
    required this.youtubeId,
    required this.sections,
    this.imageUrl,
    this.coverImageUrl,
    this.audioUrl,
    this.isFeatured = false,
    this.isTrending = false,
    this.isRecentlySearched = false,
  });

  final String id;
  final String title;
  final String englishTitle;
  final String artistId;
  final String artistName;
  final String album;
  final int year;
  final String lyricist;
  final int durationSeconds;
  final int accentHex;
  final int secondaryHex;
  final String youtubeId;
  final List<LyricSection> sections;
  final String? imageUrl;
  final String? coverImageUrl;
  final String? audioUrl;
  final bool isFeatured;
  final bool isTrending;
  final bool isRecentlySearched;

  String? get displayImageUrl {
    if (imageUrl != null && imageUrl!.trim().isNotEmpty) return imageUrl;
    if (coverImageUrl != null && coverImageUrl!.trim().isNotEmpty) {
      return coverImageUrl;
    }
    return null;
  }
}

String formatSeconds(int totalSeconds) {
  final clamped = totalSeconds < 0 ? 0 : totalSeconds;
  final minutes = clamped ~/ 60;
  final seconds = clamped % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

int parseTimeToSeconds(String? raw) {
  if (raw == null || raw.trim().isEmpty) return 0;
  final parts = raw.trim().split(':');
  if (parts.length == 2) {
    final m = int.tryParse(parts[0]) ?? 0;
    final s = int.tryParse(parts[1]) ?? 0;
    return m * 60 + s;
  }
  if (parts.length == 3) {
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    final s = int.tryParse(parts[2]) ?? 0;
    return h * 3600 + m * 60 + s;
  }
  return int.tryParse(raw.trim()) ?? 0;
}
