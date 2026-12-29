import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import 'lyricly_video_player.dart';

class _MobileLyriclyVideoController implements LyriclyVideoController {
  _MobileLyriclyVideoController({required String videoId}) : _videoId = videoId {
    _controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        playsInline: true,
        mute: false,
        strictRelatedVideos: true,
        enableCaption: false,
        showVideoAnnotations: false,
        privacyEnhancedMode: false,
        origin: 'https://www.youtube.com',
        videoStateUpdateInterval: 250,
      ),
    );

    _stateSub = _controller.videoStateStream.listen((state) {
      if (_disposed) return;
      _positionController.add(state.position.inMilliseconds / 1000.0);
    });

    _valueSub = _controller.stream.listen((value) {
      if (_disposed) return;
      _playingController.add(value.playerState == PlayerState.playing);
      if (value.error != YoutubeError.none) {
        _errorController.add('YouTube embed error (${value.error.name})');
      } else {
        _errorController.add(null);
      }
    });
  }

  late final YoutubePlayerController _controller;
  StreamSubscription<YoutubeVideoState>? _stateSub;
  StreamSubscription<YoutubePlayerValue>? _valueSub;
  String _videoId;
  bool _disposed = false;

  final _positionController = StreamController<double>.broadcast();
  final _playingController = StreamController<bool>.broadcast();
  final _errorController = StreamController<String?>.broadcast();

  @override
  String get videoId => _videoId;

  @override
  Stream<double> get positionStream => _positionController.stream;

  @override
  Stream<bool> get playingStream => _playingController.stream;

  @override
  Stream<String?> get errorStream => _errorController.stream;

  @override
  void loadVideo(String videoId) {
    if (_disposed) return;
    _videoId = videoId;
    _controller.cueVideoById(videoId: videoId);
  }

  @override
  void seekTo(double seconds, {bool play = true}) {
    if (_disposed) return;
    _controller.seekTo(seconds: seconds, allowSeekAhead: true);
    if (play) {
      _controller.playVideo();
    }
  }

  @override
  void play() {
    if (_disposed) return;
    _controller.playVideo();
  }

  @override
  void pause() {
    if (_disposed) return;
    _controller.pauseVideo();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _stateSub?.cancel();
    _valueSub?.cancel();
    _controller.close();
    _positionController.close();
    _playingController.close();
    _errorController.close();
  }
}

LyriclyVideoController createLyriclyVideoController({required String videoId}) =>
    _MobileLyriclyVideoController(videoId: videoId);

Widget buildLyriclyVideoView(LyriclyVideoController controller) {
  final mobileCtrl = controller as _MobileLyriclyVideoController;
  return YoutubePlayer(
    key: ValueKey(mobileCtrl.videoId),
    controller: mobileCtrl._controller,
    aspectRatio: 16 / 9,
  );
}
