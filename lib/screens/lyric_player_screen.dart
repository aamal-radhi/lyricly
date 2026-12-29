import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../models/lyricly_models.dart';
import '../services/lyricly_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class LyricPlayerScreen extends StatefulWidget {
  const LyricPlayerScreen({super.key, this.songId});

  final String? songId;

  @override
  State<LyricPlayerScreen> createState() => _LyricPlayerScreenState();
}

class _LyricPlayerScreenState extends State<LyricPlayerScreen> {
  Song? _song;
  Song get _activeSong => _song!;
  YoutubePlayerController? _ytController;
  StreamSubscription<YoutubeVideoState>? _ytStateSub;
  String? _loadedYoutubeId;

  bool _showArabic = true;
  bool _showRoman = true;
  bool _showEnglish = true;
  bool _isPlaying = false;
  int _currentSeconds = 0;
  Timer? _fallbackTimer;
  final Map<int, GlobalKey> _sectionKeys = {};
  int? _lastActiveSectionNumber;

  void _maybeAutoScroll(int seconds) {
    final song = _song;
    if (song == null) return;
    LyricSection? active;
    for (final s in song.sections) {
      if (seconds >= s.startSeconds && seconds <= s.endSeconds) {
        active = s;
        break;
      }
    }
    if (active == null || active.number == _lastActiveSectionNumber) return;
    _lastActiveSectionNumber = active.number;
    final ctx = _sectionKeys[active.number]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        alignment: 0.2,
      );
    }
  }

  bool get _hasValidYoutubeId {
    final id = _song?.youtubeId ?? '';
    return RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(id);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final catalog = CatalogScope.of(context);
    final updated = catalog.songById(widget.songId);
    catalog.setLastSongId(updated.id);
    if (_song == null ||
        _song!.id != updated.id ||
        _song!.sections.length != updated.sections.length ||
        _song!.youtubeId != updated.youtubeId) {
      _song = updated;
      _currentSeconds = _song!.sections.isNotEmpty
          ? _song!.sections.first.startSeconds
          : 0;
      _lastActiveSectionNumber = null;
      _syncYoutubeController(updated);
    }
  }

  @override
  void didUpdateWidget(covariant LyricPlayerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.songId != widget.songId) {
      _stopFallbackTimer();
      final catalog = CatalogScope.of(context);
      final updated = catalog.songById(widget.songId);
      catalog.setLastSongId(updated.id);
      setState(() {
        _song = updated;
        _isPlaying = false;
        _lastActiveSectionNumber = null;
        _currentSeconds = updated.sections.isNotEmpty
            ? updated.sections.first.startSeconds
            : 0;
      });
      _syncYoutubeController(updated);
    }
  }

  void _syncYoutubeController(Song song) {
    final id = song.youtubeId;
    final isValid = RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(id);
    if (!isValid) {
      _disposeYoutubeController();
      return;
    }

    if (_ytController != null && _loadedYoutubeId == id) {
      return;
    }

    if (_ytController == null) {
      _ytController = YoutubePlayerController.fromVideoId(
        videoId: id,
        autoPlay: false,
        params: const YoutubePlayerParams(
          showControls: true,
          showFullscreenButton: true,
          playsInline: true,
          mute: false,
          strictRelatedVideos: true,
          privacyEnhancedMode: false,
        ),
      );
      _loadedYoutubeId = id;
      _ytStateSub = _ytController!.videoStateStream.listen((state) {
        if (!mounted) return;
        final sec = state.position.inSeconds;
        if (sec != _currentSeconds) {
          setState(() => _currentSeconds = sec);
          _maybeAutoScroll(sec);
        }
      });
    } else {
      _loadedYoutubeId = id;
      _ytController!.cueVideoById(videoId: id);
    }
  }

  void _disposeYoutubeController() {
    _ytStateSub?.cancel();
    _ytStateSub = null;
    _ytController?.close();
    _ytController = null;
    _loadedYoutubeId = null;
  }

  @override
  void dispose() {
    _stopFallbackTimer();
    _disposeYoutubeController();
    super.dispose();
  }

  void _stopFallbackTimer() {
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
  }

  void _toggleFallbackPlay() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
    if (_isPlaying) {
      _fallbackTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          if (_currentSeconds < _activeSong.durationSeconds) {
            _currentSeconds++;
          } else {
            _currentSeconds = 0;
            _isPlaying = false;
            _stopFallbackTimer();
          }
        });
      });
    } else {
      _stopFallbackTimer();
    }
  }

  void _seekTo(int seconds) {
    final target = seconds.clamp(0, _activeSong.durationSeconds);
    setState(() => _currentSeconds = target);

    if (_ytController != null && _hasValidYoutubeId) {
      _ytController!.seekTo(
        seconds: target.toDouble(),
        allowSeekAhead: true,
      );
      _ytController!.playVideo();
      return;
    }

    if (!_isPlaying) {
      _isPlaying = true;
      _fallbackTimer?.cancel();
      _fallbackTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          if (_currentSeconds < _activeSong.durationSeconds) {
            _currentSeconds++;
          } else {
            _isPlaying = false;
            _stopFallbackTimer();
          }
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return AmbientBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            icon: Icon(Icons.arrow_back_rounded, color: p.textPrimary),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
          ),
          centerTitle: true,
          title: Column(
            children: [
              Text(
                _activeSong.title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
              Text(
                '(${_activeSong.englishTitle})',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: p.textMuted,
                ),
              ),
            ],
          ),
          actions: const [
            ThemeToggleButton(),
            SizedBox(width: 16),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;
            if (isWide) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(
                        child: _buildPlayerPane(context),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 6,
                      child: _buildLyricsPane(context, scrollable: true),
                    ),
                  ],
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPlayerPane(context),
                  const SizedBox(height: 14),
                  Expanded(
                    child: _buildLyricsPane(context, scrollable: true),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPlayerPane(BuildContext context) {
    final p = context.palette;
    final primary = Color(_activeSong.accentHex);
    final secondary = Color(_activeSong.secondaryHex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_ytController != null && _hasValidYoutubeId)
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: p.border),
              ),
              child: YoutubePlayer(
                controller: _ytController!,
                aspectRatio: 16 / 9,
              ),
            ),
          )
        else
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    primary.withValues(alpha: 0.9),
                    secondary.withValues(alpha: 0.78),
                  ],
                ),
                border: Border.all(color: p.border),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.28),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Material(
                          color: Colors.black.withValues(alpha: 0.28),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _toggleFallbackPlay,
                            child: SizedBox(
                              width: 68,
                              height: 68,
                              child: Icon(
                                _isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${_activeSong.artistName}  •  ${_activeSong.title}',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 10,
                    child: Column(
                      children: [
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 6,
                            ),
                            activeTrackColor: Colors.white,
                            inactiveTrackColor:
                                Colors.white.withValues(alpha: 0.3),
                            thumbColor: Colors.white,
                          ),
                          child: Slider(
                            value: _currentSeconds
                                .toDouble()
                                .clamp(0, _activeSong.durationSeconds.toDouble()),
                            min: 0,
                            max: _activeSong.durationSeconds.toDouble(),
                            onChanged: (v) =>
                                setState(() => _currentSeconds = v.round()),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              formatSeconds(_currentSeconds),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            Text(
                              formatSeconds(_activeSong.durationSeconds),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            MetaChip(label: 'ALBUM', value: _activeSong.album),
            MetaChip(label: 'YEAR', value: '${_activeSong.year}'),
            MetaChip(label: 'LYRICIST', value: _activeSong.lyricist),
          ],
        ),
      ],
    );
  }

  Widget _buildLyricsPane(BuildContext context, {required bool scrollable}) {
    final p = context.palette;

    final controls = Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _LangTogglePill(
                label: 'عربي',
                isSelected: _showArabic,
                onTap: () {
                  if (_showArabic && !_showRoman && !_showEnglish) return;
                  setState(() => _showArabic = !_showArabic);
                },
              ),
              _LangTogglePill(
                label: 'Romanization',
                isSelected: _showRoman,
                onTap: () {
                  if (_showRoman && !_showArabic && !_showEnglish) return;
                  setState(() => _showRoman = !_showRoman);
                },
              ),
              _LangTogglePill(
                label: 'English',
                isSelected: _showEnglish,
                onTap: () {
                  if (_showEnglish && !_showArabic && !_showRoman) return;
                  setState(() => _showEnglish = !_showEnglish);
                },
              ),
            ],
          ),
        ),
      ],
    );

    final sectionsList = _activeSong.sections.map((section) {
      final isActive = _currentSeconds >= section.startSeconds &&
          _currentSeconds <= section.endSeconds;
      final sectionKey = _sectionKeys.putIfAbsent(
        section.number,
        GlobalKey.new,
      );
      return Padding(
        key: sectionKey,
        padding: const EdgeInsets.only(bottom: 14),
        child: LyriclyCard(
          isActive: isActive,
          borderRadius: 20,
          padding: const EdgeInsets.all(18),
          onTap: () => _seekTo(section.startSeconds),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SECTION ${section.number}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: isActive ? p.accent : p.textMuted,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isActive ? p.accentSoft : p.surfaceElevated,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isActive
                            ? p.accent.withValues(alpha: 0.45)
                            : p.border,
                      ),
                    ),
                    child: Text(
                      section.timeRangeLabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isActive ? p.accent : p.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              for (int i = 0; i < section.lines.length; i++) ...[
                _LyricLineBlock(
                  line: section.lines[i],
                  showArabic: _showArabic,
                  showRoman: _showRoman,
                  showEnglish: _showEnglish,
                ),
                if (i < section.lines.length - 1) const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      );
    }).toList();

    if (!scrollable) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          controls,
          const SizedBox(height: 16),
          ...sectionsList,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        controls,
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: sectionsList,
          ),
        ),
      ],
    );
  }
}

class _LangTogglePill extends StatelessWidget {
  const _LangTogglePill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: isSelected ? p.activePillBg : p.surfaceElevated,
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? p.activePillBg : p.border,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSelected ? p.activePillFg : p.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _LyricLineBlock extends StatelessWidget {
  const _LyricLineBlock({
    required this.line,
    required this.showArabic,
    required this.showRoman,
    required this.showEnglish,
  });

  final LyricLine line;
  final bool showArabic;
  final bool showRoman;
  final bool showEnglish;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showArabic) ...[
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              line.arabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                height: 1.5,
                color: p.arabicText,
              ),
            ),
          ),
          const SizedBox(height: 4),
        ],
        if (showRoman) ...[
          Text(
            line.romanization,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.4,
              color: p.romanText,
            ),
          ),
          const SizedBox(height: 2),
        ],
        if (showEnglish)
          Text(
            line.english,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.45,
              color: p.englishText,
            ),
          ),
      ],
    );
  }
}
