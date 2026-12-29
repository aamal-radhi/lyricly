import 'package:flutter/widgets.dart';

import 'lyricly_video_player_mobile.dart'
    if (dart.library.js_interop) 'lyricly_video_player_web.dart' as impl;

/// Cross-platform YouTube playback controller:
/// - On Web: mounts a direct first-level `YT.Player` iframe (no `srcdoc` wrapper)
///   with reliable 200ms `getCurrentTime()` polling and proper origin matching.
/// - On Android / iOS: wraps `youtube_player_iframe`.
abstract class LyriclyVideoController {
  factory LyriclyVideoController({required String videoId}) =>
      impl.createLyriclyVideoController(videoId: videoId);

  String get videoId;
  Stream<double> get positionStream;
  Stream<bool> get playingStream;
  Stream<String?> get errorStream;

  void loadVideo(String videoId);
  void seekTo(double seconds, {bool play = true});
  void play();
  void pause();
  void dispose();
}

/// Renders the embedded 16:9 YouTube player for [controller].
class LyriclyVideoPlayer extends StatelessWidget {
  const LyriclyVideoPlayer({
    super.key,
    required this.controller,
    this.aspectRatio = 16 / 9,
  });

  final LyriclyVideoController controller;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: impl.buildLyriclyVideoView(controller),
    );
  }
}
