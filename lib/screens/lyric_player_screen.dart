import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
  bool _showArabic = true;
  bool _showRoman = true;
  bool _showEnglish = true;
  bool _isPlaying = false;
  int _currentSeconds = 0;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final updated = CatalogScope.of(context).songById(widget.songId);
    if (_song == null || _song!.id != updated.id || _song!.sections.length != updated.sections.length) {
      _song = updated;
      _currentSeconds = _song!.sections.isNotEmpty
          ? _song!.sections.first.startSeconds
          : 0;
    }
  }

  @override
  void didUpdateWidget(covariant LyricPlayerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.songId != widget.songId) {
      _stopTimer();
      final updated = CatalogScope.of(context).songById(widget.songId);
      setState(() {
        _song = updated;
        _isPlaying = false;
        _currentSeconds = updated.sections.isNotEmpty
            ? updated.sections.first.startSeconds
            : 0;
      });
    }
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
    if (_isPlaying) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          if (_currentSeconds < _activeSong.durationSeconds) {
            _currentSeconds++;
          } else {
            _currentSeconds = 0;
            _isPlaying = false;
            _stopTimer();
          }
        });
      });
    } else {
      _stopTimer();
    }
  }

  void _seekTo(int seconds) {
    setState(() {
      _currentSeconds = seconds.clamp(0, _activeSong.durationSeconds);
      if (!_isPlaying) {
        _isPlaying = true;
        _timer?.cancel();
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (!mounted) return;
          setState(() {
            if (_currentSeconds < _activeSong.durationSeconds) {
              _currentSeconds++;
            } else {
              _isPlaying = false;
              _stopTimer();
            }
          });
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return AmbientBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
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

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _buildPlayerPane(context),
                const SizedBox(height: 20),
                _buildLyricsPane(context, scrollable: false),
              ],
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
        // 16:9 interactive stage / video placeholder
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
                          onTap: _togglePlay,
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
                          value: _currentSeconds.toDouble(),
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
                onTap: () => setState(() => _showArabic = !_showArabic),
              ),
              _LangTogglePill(
                label: 'Romanization',
                isSelected: _showRoman,
                onTap: () => setState(() => _showRoman = !_showRoman),
              ),
              _LangTogglePill(
                label: 'English',
                isSelected: _showEnglish,
                onTap: () => setState(() => _showEnglish = !_showEnglish),
              ),
            ],
          ),
        ),
      ],
    );

    final sectionsList = _activeSong.sections.map((section) {
      final isActive = _currentSeconds >= section.startSeconds &&
          _currentSeconds <= section.endSeconds;
      return Padding(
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
