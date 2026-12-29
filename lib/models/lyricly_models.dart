class Artist {
  const Artist({
    required this.id,
    required this.name,
    required this.bio,
    required this.trendingRank,
    required this.initials,
    required this.origin,
  });

  final String id;
  final String name;
  final String bio;
  final String trendingRank;
  final String initials;
  final String origin;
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
    this.isFeatured = false,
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
  final bool isFeatured;
}

String formatSeconds(int totalSeconds) {
  final clamped = totalSeconds < 0 ? 0 : totalSeconds;
  final minutes = clamped ~/ 60;
  final seconds = clamped % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
