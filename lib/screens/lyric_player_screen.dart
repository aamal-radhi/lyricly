import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/lyricly_models.dart';
import '../services/lyricly_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/lyricly_video_player.dart';

class LyricPlayerScreen extends StatefulWidget {
  const LyricPlayerScreen({super.key, this.songId});

  final String? songId;

  @override
  State<LyricPlayerScreen> createState() => _LyricPlayerScreenState();
}

class _LyricPlayerScreenState extends State<LyricPlayerScreen>
    with SingleTickerProviderStateMixin {
  Song? _song;
  Song get _activeSong => _song!;

  LyriclyVideoController? _videoController;
  StreamSubscription<double>? _posSub;
  StreamSubscription<bool>? _playingSub;
  StreamSubscription<String?>? _errorSub;
  String? _loadedYoutubeId;
  String? _playerError;
  bool _isVideoPlaying = false;

  // Language toggles (at least one must always stay ON; targeting non-Arabic users)
  bool _showArabic = false;
  bool _showRoman = true;
  bool _showEnglish = true;
  String? _nudgedLang;
  bool _showLangHint = false;
  Timer? _langHintTimer;
  late final AnimationController _nudgeController;
  late final Animation<double> _nudgeOffset;

  // Playback position & auto-scroll state
  bool _isFallbackPlaying = false;
  double _currentPosition = 0.0;
  bool _hasStartedPlayback = false;
  Timer? _fallbackTimer;

  final ScrollController _lyricsScrollController = ScrollController();
  final GlobalKey _lyricsViewportKey = GlobalKey();
  final Map<int, GlobalKey> _sectionKeys = {};
  final Map<String, GlobalKey> _lineKeys = {};
  int? _lastActiveSectionNumber;
  int? _lastActiveLineIndex;
  bool _autoScrollEnabled = true;
  bool _autoScrollPausedByUser = false;
  bool _isProgrammaticScroll = false;
  Timer? _programmaticGuardTimer;

  int get _activeLanguageCount =>
      (_showArabic ? 1 : 0) + (_showRoman ? 1 : 0) + (_showEnglish ? 1 : 0);

  bool _isValidYoutubeId(String id) =>
      RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(id);

  bool get _hasValidYoutubeId => _isValidYoutubeId(_song?.youtubeId ?? '');

  @override
  void initState() {
    super.initState();
    _nudgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _nudgeOffset = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -6), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -6, end: 6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6, end: -4), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -4, end: 4), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 4, end: 0), weight: 1),
    ]).animate(
      CurvedAnimation(parent: _nudgeController, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final catalog = CatalogScope.of(context);
    final updated = catalog.songById(widget.songId);
    catalog.setLastSongId(updated.id);

    final songChanged = _song == null || _song!.id != updated.id;
    final dataHydrated = _song != null &&
        (_song!.sections.length != updated.sections.length ||
            _song!.youtubeId != updated.youtubeId ||
            _song!.displayImageUrl != updated.displayImageUrl);

    if (songChanged || dataHydrated) {
      if (songChanged) {
        _resetSongState(updated);
      } else {
        _song = updated;
        _sectionKeys.clear();
        _lineKeys.clear();
        _lastActiveSectionNumber = null;
        _lastActiveLineIndex = null;
      }
      if (!catalog.isLoading || _isValidYoutubeId(updated.youtubeId)) {
        _syncVideoController(updated);
      }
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
      setState(() => _resetSongState(updated));
      if (!catalog.isLoading || _isValidYoutubeId(updated.youtubeId)) {
        _syncVideoController(updated);
      } else {
        _disposeVideoController();
      }
    }
  }

  void _resetSongState(Song updated) {
    _song = updated;
    _isFallbackPlaying = false;
    _isVideoPlaying = false;
    _hasStartedPlayback = false;
    _playerError = null;
    _currentPosition = 0.0;
    _lastActiveSectionNumber = null;
    _lastActiveLineIndex = null;
    _autoScrollPausedByUser = false;
    _sectionKeys.clear();
    _lineKeys.clear();
    if (_lyricsScrollController.hasClients) {
      _lyricsScrollController.jumpTo(0);
    }
  }

  void _syncVideoController(Song song) {
    final id = song.youtubeId.trim();
    if (!_isValidYoutubeId(id)) {
      _disposeVideoController();
      return;
    }

    if (_videoController != null && _loadedYoutubeId == id) {
      return;
    }

    _disposeVideoController();
    _loadedYoutubeId = id;
    _playerError = null;

    final controller = LyriclyVideoController(videoId: id);
    _videoController = controller;

    _posSub = controller.positionStream.listen((pos) {
      if (!mounted) return;
      if ((pos - _currentPosition).abs() >= 0.1 || !_hasStartedPlayback) {
        setState(() {
          _currentPosition = pos;
          if (pos > 0.05 || _isVideoPlaying) {
            _hasStartedPlayback = true;
          }
        });
        _maybeAutoScroll(pos);
      }
    });

    _playingSub = controller.playingStream.listen((playing) {
      if (!mounted) return;
      if (playing != _isVideoPlaying) {
        setState(() {
          _isVideoPlaying = playing;
          if (playing) _hasStartedPlayback = true;
        });
        if (playing) {
          _maybeAutoScroll(_currentPosition, force: true);
        }
      }
    });

    _errorSub = controller.errorStream.listen((err) {
      if (!mounted) return;
      if (err != _playerError) {
        setState(() => _playerError = err);
      }
    });
  }

  void _disposeVideoController() {
    _posSub?.cancel();
    _posSub = null;
    _playingSub?.cancel();
    _playingSub = null;
    _errorSub?.cancel();
    _errorSub = null;
    _videoController?.dispose();
    _videoController = null;
    _loadedYoutubeId = null;
  }

  @override
  void dispose() {
    _stopFallbackTimer();
    _langHintTimer?.cancel();
    _programmaticGuardTimer?.cancel();
    _nudgeController.dispose();
    _lyricsScrollController.dispose();
    _disposeVideoController();
    super.dispose();
  }

  void _stopFallbackTimer() {
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
  }

  LyricSection? _findActiveSection(double position) {
    final sections = _song?.sections ?? const [];
    for (int i = 0; i < sections.length; i++) {
      final s = sections[i];
      final isLast = i == sections.length - 1;
      if (position >= s.startSeconds &&
          (isLast ? position <= s.endSeconds + 2 : position < s.endSeconds)) {
        return s;
      }
    }
    return null;
  }

  int _computeActiveLineIndex(LyricSection section, double position) {
    if (section.lines.isEmpty) return 0;
    final duration = (section.endSeconds - section.startSeconds).clamp(1, 9999);
    final progress = ((position - section.startSeconds) / duration).clamp(
      0.0,
      0.9999,
    );
    return (progress * section.lines.length)
        .floor()
        .clamp(0, section.lines.length - 1);
  }

  LyricSection? _findNextSection(double position) {
    final sections = _song?.sections ?? const [];
    for (final s in sections) {
      if (s.startSeconds > position) return s;
    }
    return null;
  }

  /// Smoothly scrolls the active section (or active line within a tall section)
  /// into view using exact RenderBox coordinates relative to the viewport.
  void _scrollWidgetKeyToViewport(
    GlobalKey targetKey, {
    double topInset = 10.0,
    bool onlyIfNearBottom = false,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_lyricsScrollController.hasClients) return;
      final targetCtx = targetKey.currentContext;
      final viewportCtx = _lyricsViewportKey.currentContext;
      if (targetCtx == null || viewportCtx == null) return;

      final targetBox = targetCtx.findRenderObject() as RenderBox?;
      final viewportBox = viewportCtx.findRenderObject() as RenderBox?;
      if (targetBox == null ||
          viewportBox == null ||
          !targetBox.hasSize ||
          !viewportBox.hasSize) {
        return;
      }

      final viewportTop = viewportBox.localToGlobal(Offset.zero).dy;
      final viewportHeight = viewportBox.size.height;
      final targetTop = targetBox.localToGlobal(Offset.zero).dy;
      final targetBottom = targetTop + targetBox.size.height;
      final relativeTop = targetTop - viewportTop;
      final relativeBottom = targetBottom - viewportTop;

      if (onlyIfNearBottom) {
        // Keep scrolling smooth: only advance when the active line goes past
        // the lower third or above the top edge of the lyrics viewport.
        final isComfortablyVisible =
            relativeTop >= 8 && relativeBottom <= viewportHeight * 0.78;
        if (isComfortablyVisible) return;
      }

      final desiredOffset =
          (_lyricsScrollController.offset + relativeTop - topInset).clamp(
            0.0,
            _lyricsScrollController.position.maxScrollExtent,
          );

      if ((desiredOffset - _lyricsScrollController.offset).abs() < 4) return;

      _isProgrammaticScroll = true;
      _programmaticGuardTimer?.cancel();
      _lyricsScrollController
          .animateTo(
            desiredOffset,
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() {
            _programmaticGuardTimer?.cancel();
            _programmaticGuardTimer = Timer(
              const Duration(milliseconds: 120),
              () => _isProgrammaticScroll = false,
            );
          });
    });
  }

  void _maybeAutoScroll(double position, {bool force = false}) {
    if (!force && (!_autoScrollEnabled || _autoScrollPausedByUser)) return;
    final active = _findActiveSection(position);
    if (active == null) return;

    final lineIdx = _computeActiveLineIndex(active, position);
    final sectionChanged = active.number != _lastActiveSectionNumber;
    final lineChanged = lineIdx != _lastActiveLineIndex;

    if (!force && !sectionChanged && !lineChanged) return;

    _lastActiveSectionNumber = active.number;
    _lastActiveLineIndex = lineIdx;

    if (force || sectionChanged) {
      // Align the top of the active SECTION card right near the top of the
      // lyrics pane — even when the card is taller than the mobile screen.
      final sectionKey = _sectionKeys[active.number];
      if (sectionKey != null) {
        _scrollWidgetKeyToViewport(sectionKey, topInset: 10);
      }
      return;
    }

    // Within a tall section, smoothly follow the active line so later lines
    // never stay hidden below the fold on mobile screens.
    final lineKey = _lineKeys['${active.number}_$lineIdx'];
    if (lineKey != null) {
      final viewportHeight =
          (_lyricsViewportKey.currentContext?.findRenderObject() as RenderBox?)
              ?.size
              .height ??
          360;
      _scrollWidgetKeyToViewport(
        lineKey,
        topInset: (viewportHeight * 0.24).clamp(24.0, 96.0),
        onlyIfNearBottom: true,
      );
    }
  }

  void _resyncScroll() {
    setState(() {
      _autoScrollEnabled = true;
      _autoScrollPausedByUser = false;
    });
    _maybeAutoScroll(_currentPosition, force: true);
  }

  void _toggleFallbackPlay() {
    setState(() {
      _isFallbackPlaying = !_isFallbackPlaying;
      if (_isFallbackPlaying) _hasStartedPlayback = true;
    });
    if (_isFallbackPlaying) {
      _maybeAutoScroll(_currentPosition, force: true);
      _fallbackTimer = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!mounted) return;
        setState(() {
          if (_currentPosition < _activeSong.durationSeconds) {
            _currentPosition += 0.25;
          } else {
            _currentPosition = 0;
            _isFallbackPlaying = false;
            _stopFallbackTimer();
          }
        });
        _maybeAutoScroll(_currentPosition);
      });
    } else {
      _stopFallbackTimer();
    }
  }

  void _seekTo(int seconds) {
    final target = seconds.clamp(0, _activeSong.durationSeconds).toDouble();
    setState(() {
      _currentPosition = target;
      _hasStartedPlayback = true;
      _autoScrollPausedByUser = false;
    });
    _maybeAutoScroll(target, force: true);

    if (_videoController != null && _hasValidYoutubeId) {
      _videoController!.seekTo(target, play: true);
      return;
    }

    if (!_isFallbackPlaying) {
      _isFallbackPlaying = true;
      _fallbackTimer?.cancel();
      _fallbackTimer = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!mounted) return;
        setState(() {
          if (_currentPosition < _activeSong.durationSeconds) {
            _currentPosition += 0.25;
          } else {
            _isFallbackPlaying = false;
            _stopFallbackTimer();
          }
        });
        _maybeAutoScroll(_currentPosition);
      });
    }
  }

  void _handleLanguageToggle(String langKey) {
    final isCurrentlyOn = switch (langKey) {
      'ar' => _showArabic,
      'rom' => _showRoman,
      _ => _showEnglish,
    };

    if (isCurrentlyOn && _activeLanguageCount == 1) {
      _langHintTimer?.cancel();
      setState(() {
        _nudgedLang = langKey;
        _showLangHint = true;
      });
      _nudgeController.forward(from: 0);
      _langHintTimer = Timer(const Duration(milliseconds: 2200), () {
        if (mounted) {
          setState(() => _showLangHint = false);
        }
      });
      return;
    }

    setState(() {
      _showLangHint = false;
      switch (langKey) {
        case 'ar':
          _showArabic = !_showArabic;
        case 'rom':
          _showRoman = !_showRoman;
        case 'en':
          _showEnglish = !_showEnglish;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final catalog = CatalogScope.of(context);
    final screenSize = MediaQuery.sizeOf(context);
    final isShortLandscape =
        screenSize.width >= 560 &&
        screenSize.width > screenSize.height &&
        screenSize.height < 500;

    return AmbientBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          toolbarHeight: isShortLandscape ? 44 : 54,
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
          title: isShortLandscape
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        _activeSong.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    if (_activeSong.englishTitle.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '(${_activeSong.englishTitle})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: p.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                )
              : Column(
                  children: [
                    Text(
                      _activeSong.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                    if (_activeSong.englishTitle.isNotEmpty)
                      Text(
                        '(${_activeSong.englishTitle})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: p.textSecondary,
                        ),
                      ),
                  ],
                ),
          actions: const [
            ThemeToggleButton(),
            SizedBox(width: 14),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isTwoColumn = constraints.maxWidth >= 900 ||
                (constraints.maxWidth >= 560 &&
                    constraints.maxWidth > constraints.maxHeight);
            final compactLandscape = isTwoColumn && constraints.maxHeight < 500;
            final isCompact = !isTwoColumn || compactLandscape;

            final double maxVideoHeight;
            if (!isTwoColumn) {
              maxVideoHeight = (constraints.maxHeight * 0.36).clamp(
                140.0,
                240.0,
              );
            } else if (compactLandscape) {
              maxVideoHeight = (constraints.maxHeight * 0.64).clamp(
                130.0,
                220.0,
              );
            } else {
              maxVideoHeight = double.infinity;
            }

            final horizontalPad = compactLandscape
                ? 14.0
                : (isTwoColumn ? 24.0 : 12.0);
            final topPad = isCompact ? 4.0 : 10.0;
            final bottomPad = isTwoColumn && !compactLandscape ? 16.0 : 0.0;
            final gap = compactLandscape ? 14.0 : (isTwoColumn ? 24.0 : 10.0);

            return Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                topPad,
                horizontalPad,
                bottomPad,
              ),
              child: Flex(
                direction: isTwoColumn ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: isTwoColumn
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    flex: isTwoColumn ? 5 : 0,
                    fit: isTwoColumn ? FlexFit.tight : FlexFit.loose,
                    child: SingleChildScrollView(
                      physics: isTwoColumn
                          ? const ClampingScrollPhysics()
                          : const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.only(
                        bottom: compactLandscape ? 10 : 0,
                      ),
                      child: _buildPlayerPane(
                        context,
                        catalog: catalog,
                        isCompact: isCompact,
                        maxVideoHeight: maxVideoHeight,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: isTwoColumn ? gap : 0,
                    height: isTwoColumn ? 0 : gap,
                  ),
                  Expanded(
                    flex: isTwoColumn ? 6 : 1,
                    child: _buildLyricsPane(context, isCompact: isCompact),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPlayerPane(
    BuildContext context, {
    required CatalogController catalog,
    required bool isCompact,
    required double maxVideoHeight,
  }) {
    final p = context.palette;
    final showLoadingState = catalog.isLoading && !_hasValidYoutubeId;

    Widget mediaBox;
    if (showLoadingState) {
      mediaBox = _buildLoadingStage(context);
    } else if (_videoController != null && _hasValidYoutubeId) {
      mediaBox = ClipRRect(
        borderRadius: BorderRadius.circular(isCompact ? 16 : 22),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(isCompact ? 16 : 22),
            border: Border.all(color: p.border),
          ),
          child: LyriclyVideoPlayer(
            key: ValueKey(_loadedYoutubeId),
            controller: _videoController!,
            aspectRatio: 16 / 9,
          ),
        ),
      );
    } else {
      mediaBox = _buildFallbackStage(context, isCompact: isCompact);
    }

    // Keep Center -> ConstrainedBox -> AspectRatio permanently in the tree so
    // rotating between portrait and landscape never reparents HtmlElementView.
    mediaBox = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxVideoHeight),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: mediaBox,
        ),
      ),
    );

    final metadataChips = [
      MetaChip(label: 'ALBUM', value: _activeSong.album),
      MetaChip(label: 'YEAR', value: '${_activeSong.year}'),
      MetaChip(label: 'LYRICIST', value: _activeSong.lyricist),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        mediaBox,
        if (_playerError != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: p.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.border),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 16, color: p.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Video playback unavailable in this embed. Tap a section card to read along.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: p.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: isCompact ? 10 : 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: metadataChips,
        ),
      ],
    );
  }

  Widget _buildLoadingStage(BuildContext context) {
    final p = context.palette;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: p.surfaceElevated,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.border),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: p.accent,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Loading player...',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: p.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackStage(BuildContext context, {required bool isCompact}) {
    final p = context.palette;
    final primary = Color(_activeSong.accentHex);
    final secondary = Color(_activeSong.secondaryHex);

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isCompact ? 16 : 22),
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
              color: primary.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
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
                        width: 60,
                        height: 60,
                        child: Icon(
                          _isFallbackPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 36,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_activeSong.artistName}  •  ${_activeSong.title}',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 8,
              child: Column(
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 5,
                      ),
                      activeTrackColor: Colors.white,
                      inactiveTrackColor: Colors.white.withValues(alpha: 0.3),
                      thumbColor: Colors.white,
                    ),
                    child: Slider(
                      value: _currentPosition
                          .clamp(0.0, _activeSong.durationSeconds.toDouble()),
                      min: 0,
                      max: _activeSong.durationSeconds.toDouble(),
                      onChanged: (v) {
                        setState(() {
                          _currentPosition = v;
                          _hasStartedPlayback = true;
                        });
                        _maybeAutoScroll(v);
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        formatSeconds(_currentPosition.floor()),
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
    );
  }

  Widget _buildLyricsPane(BuildContext context, {required bool isCompact}) {
    final p = context.palette;
    final activeSection =
        _hasStartedPlayback ? _findActiveSection(_currentPosition) : null;
    final activeLineIdx = activeSection != null
        ? _computeActiveLineIndex(activeSection, _currentPosition)
        : null;
    final nextSection =
        _hasStartedPlayback && activeSection == null
            ? _findNextSection(_currentPosition)
            : null;
    final isPlayingNow = _isVideoPlaying || _isFallbackPlaying;
    final onlyOneLangOn = _activeLanguageCount == 1;

    final toggleBar = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildAnimatedLangPill(
            langKey: 'ar',
            label: 'عربي',
            isSelected: _showArabic,
            isLocked: _showArabic && onlyOneLangOn,
          ),
          const SizedBox(width: 8),
          _buildAnimatedLangPill(
            langKey: 'rom',
            label: 'Romanization',
            isSelected: _showRoman,
            isLocked: _showRoman && onlyOneLangOn,
          ),
          const SizedBox(width: 8),
          _buildAnimatedLangPill(
            langKey: 'en',
            label: 'English',
            isSelected: _showEnglish,
            isLocked: _showEnglish && onlyOneLangOn,
          ),
          const SizedBox(width: 10),
          _AutoScrollPill(
            enabled: _autoScrollEnabled,
            paused: _autoScrollPausedByUser,
            onTap: () {
              if (_autoScrollPausedByUser) {
                _resyncScroll();
              } else {
                setState(() => _autoScrollEnabled = !_autoScrollEnabled);
                if (_autoScrollEnabled) {
                  _maybeAutoScroll(_currentPosition, force: true);
                }
              }
            },
          ),
        ],
      ),
    );

    final sectionsList = _activeSong.sections.map((section) {
      final isActive = activeSection?.number == section.number;
      final sectionKey = _sectionKeys.putIfAbsent(
        section.number,
        GlobalKey.new,
      );
      final duration = (section.endSeconds - section.startSeconds).clamp(1, 9999);
      final progress = isActive
          ? ((_currentPosition - section.startSeconds) / duration)
              .clamp(0.0, 1.0)
          : 0.0;

      return Padding(
        key: sectionKey,
        padding: EdgeInsets.only(bottom: isCompact ? 10 : 14),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 280),
          opacity: activeSection != null && !isActive ? 0.62 : 1.0,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 280),
            scale: activeSection != null && !isActive ? 0.985 : 1.0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  LyriclyCard(
                    isActive: isActive,
                    borderRadius: 20,
                    padding: EdgeInsets.all(isCompact ? 14 : 18),
                    onTap: () => _seekTo(section.startSeconds),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isActive && isPlayingNow) ...[
                                  _MiniEqualizer(color: p.accent),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  'SECTION ${section.number}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                    color: isActive ? p.accent : p.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? p.accentSoft
                                    : p.surfaceElevated,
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
                                  color:
                                      isActive ? p.accent : p.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isCompact ? 10 : 14),
                        for (int i = 0; i < section.lines.length; i++) ...[
                          AnimatedOpacity(
                            key: _lineKeys.putIfAbsent(
                              '${section.number}_$i',
                              GlobalKey.new,
                            ),
                            duration: const Duration(milliseconds: 220),
                            opacity: isActive &&
                                    isPlayingNow &&
                                    activeLineIdx != null &&
                                    activeLineIdx != i
                                ? 0.72
                                : 1.0,
                            child: _LyricLineBlock(
                              line: section.lines[i],
                              showArabic: _showArabic,
                              showRoman: _showRoman,
                              showEnglish: _showEnglish,
                              isCompact: isCompact,
                            ),
                          ),
                          if (i < section.lines.length - 1)
                            SizedBox(height: isCompact ? 10 : 14),
                        ],
                      ],
                    ),
                  ),
                  if (isActive)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: SizedBox(
                        height: 3.5,
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: p.accent.withValues(alpha: 0.14),
                          valueColor: AlwaysStoppedAnimation<Color>(p.accent),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        toggleBar,
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: _showLangHint
              ? Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 13,
                        color: p.accent,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'At least one language must stay on',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: p.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
        SizedBox(height: isCompact ? 10 : 14),
        Expanded(
          key: _lyricsViewportKey,
          child: Stack(
            children: [
              NotificationListener<UserScrollNotification>(
                onNotification: (notification) {
                  if (!_isProgrammaticScroll &&
                      notification.direction != ScrollDirection.idle &&
                      _autoScrollEnabled &&
                      !_autoScrollPausedByUser &&
                      _hasStartedPlayback) {
                    setState(() => _autoScrollPausedByUser = true);
                  }
                  return false;
                },
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (bounds) {
                    return const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.white,
                        Colors.white,
                        Colors.transparent,
                      ],
                      stops: [0.0, 0.03, 0.94, 1.0],
                    ).createShader(bounds);
                  },
                  child: SingleChildScrollView(
                    controller: _lyricsScrollController,
                    padding: EdgeInsets.only(
                      top: 6,
                      bottom: isCompact ? 96 : 120,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: sectionsList,
                    ),
                  ),
                ),
              ),
              if (nextSection != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: _autoScrollPausedByUser ? 56 : 12,
                  child: Center(
                    child: _FloatingStatusPill(
                      icon: Icons.music_note_rounded,
                      label:
                          'Instrumental  •  Section ${nextSection.number} at ${formatSeconds(nextSection.startSeconds)}',
                      onTap: () => _seekTo(nextSection.startSeconds),
                    ),
                  ),
                ),
              if (_autoScrollPausedByUser && activeSection != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 12,
                  child: Center(
                    child: _FloatingStatusPill(
                      icon: Icons.my_location_rounded,
                      label: 'Re-sync to Section ${activeSection.number}',
                      onTap: _resyncScroll,
                      isAccent: true,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedLangPill({
    required String langKey,
    required String label,
    required bool isSelected,
    required bool isLocked,
  }) {
    final pill = _LangTogglePill(
      label: label,
      isSelected: isSelected,
      isLocked: isLocked,
      onTap: () => _handleLanguageToggle(langKey),
    );
    if (_nudgedLang != langKey) return pill;
    return AnimatedBuilder(
      animation: _nudgeOffset,
      builder: (context, child) => Transform.translate(
        offset: Offset(_nudgeOffset.value, 0),
        child: child,
      ),
      child: pill,
    );
  }
}

class _LangTogglePill extends StatelessWidget {
  const _LangTogglePill({
    required this.label,
    required this.isSelected,
    required this.isLocked,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isLocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tooltip(
      message: isLocked
          ? 'At least one language must stay on'
          : (isSelected ? 'Hide $label' : 'Show $label'),
      child: Material(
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
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? p.activePillFg : p.textSecondary,
                  ),
                ),
                if (isLocked) ...[
                  const SizedBox(width: 5),
                  Icon(
                    Icons.lock_rounded,
                    size: 12,
                    color: p.activePillFg.withValues(alpha: 0.75),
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

class _AutoScrollPill extends StatelessWidget {
  const _AutoScrollPill({
    required this.enabled,
    required this.paused,
    required this.onTap,
  });

  final bool enabled;
  final bool paused;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final active = enabled && !paused;
    final fg = active ? p.accent : p.textMuted;

    return Tooltip(
      message: paused
          ? 'Auto-scroll paused — tap to re-sync'
          : (enabled ? 'Auto-scroll is on' : 'Auto-scroll is off'),
      child: Material(
        color: active ? p.accentSoft : p.surfaceElevated,
        shape: StadiumBorder(
          side: BorderSide(
            color: active ? p.accent.withValues(alpha: 0.5) : p.border,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  paused
                      ? Icons.sync_disabled_rounded
                      : Icons.vertical_align_center_rounded,
                  size: 13,
                  color: fg,
                ),
                const SizedBox(width: 4),
                Text(
                  paused ? 'Paused' : (enabled ? 'Auto' : 'Manual'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: fg,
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

class _FloatingStatusPill extends StatelessWidget {
  const _FloatingStatusPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isAccent = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: isAccent ? p.accent : p.surfaceElevated,
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      shape: StadiumBorder(
        side: BorderSide(
          color: isAccent ? p.accent : p.border,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: isAccent ? Colors.white : p.accent,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isAccent ? Colors.white : p.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniEqualizer extends StatefulWidget {
  const _MiniEqualizer({required this.color});

  final Color color;

  @override
  State<_MiniEqualizer> createState() => _MiniEqualizerState();
}

class _MiniEqualizerState extends State<_MiniEqualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = _ctrl.value;
        final h1 = 4 + 8 * t;
        final h2 = 12 - 7 * t;
        final h3 = 6 + 6 * (1 - t);
        return SizedBox(
          height: 12,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _bar(h1),
              const SizedBox(width: 2),
              _bar(h2),
              const SizedBox(width: 2),
              _bar(h3),
            ],
          ),
        );
      },
    );
  }

  Widget _bar(double height) => Container(
        width: 2.5,
        height: height,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(2),
        ),
      );
}

class _LyricLineBlock extends StatelessWidget {
  const _LyricLineBlock({
    required this.line,
    required this.showArabic,
    required this.showRoman,
    required this.showEnglish,
    required this.isCompact,
  });

  final LyricLine line;
  final bool showArabic;
  final bool showRoman;
  final bool showEnglish;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showRoman) ...[
          Text(
            line.romanization,
            style: GoogleFonts.plusJakartaSans(
              fontSize: isCompact ? 14.5 : 15.5,
              fontWeight: FontWeight.w400,
              height: 1.4,
              color: p.romanText,
            ),
          ),
          if (showEnglish || showArabic) const SizedBox(height: 3),
        ],
        if (showEnglish) ...[
          Text(
            line.english,
            style: GoogleFonts.plusJakartaSans(
              fontSize: isCompact ? 16 : 17,
              fontWeight: FontWeight.w700,
              height: 1.4,
              letterSpacing: -0.1,
              color: p.englishText,
            ),
          ),
          if (showArabic) const SizedBox(height: 5),
        ],
        if (showArabic)
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              line.arabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: isCompact ? 14.5 : 15.5,
                fontWeight: FontWeight.w400,
                height: 1.45,
                color: p.arabicText,
              ),
            ),
          ),
      ],
    );
  }
}
