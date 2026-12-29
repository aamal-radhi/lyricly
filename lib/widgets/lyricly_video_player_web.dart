import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import 'lyricly_video_player.dart';

@JS('LyriclyYT.mount')
external void _ytMount(
  String playerKey,
  web.HTMLElement containerEl,
  String videoId,
  JSFunction onEvent,
);

@JS('LyriclyYT.loadVideo')
external void _ytLoadVideo(String playerKey, String videoId);

@JS('LyriclyYT.seekTo')
external void _ytSeekTo(String playerKey, double seconds, bool shouldPlay);

@JS('LyriclyYT.play')
external void _ytPlay(String playerKey);

@JS('LyriclyYT.pause')
external void _ytPause(String playerKey);

@JS('LyriclyYT.destroy')
external void _ytDestroy(String playerKey);

int _nextWebPlayerId = 0;

class _WebLyriclyVideoController implements LyriclyVideoController {
  _WebLyriclyVideoController({required String videoId})
      : _videoId = videoId,
        _playerKey = 'p${_nextWebPlayerId++}' {
    viewType = 'lyricly-yt-view-$_playerKey';
    _container = web.HTMLDivElement()
      ..id = 'lyricly-yt-container-$_playerKey'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.backgroundColor = '#000000'
      ..style.overflow = 'hidden';

    ui_web.platformViewRegistry.registerViewFactory(
      viewType,
      (int viewId) => _container,
    );
  }

  late final String viewType;
  late final web.HTMLDivElement _container;
  final String _playerKey;
  String _videoId;
  bool _mounted = false;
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

  void ensureMounted() {
    if (_mounted || _disposed) return;
    _mounted = true;
    _ytMount(
      _playerKey,
      _container,
      _videoId,
      _handleJsEvent.toJS,
    );
  }

  void _handleJsEvent(JSString rawJson) {
    if (_disposed) return;
    try {
      final data = jsonDecode(rawJson.toDart);
      if (data is! Map<String, dynamic>) return;
      final type = data['type'] as String?;
      switch (type) {
        case 'ready':
          _errorController.add(null);
        case 'time':
          final t = (data['time'] as num?)?.toDouble();
          if (t != null && !t.isNaN) {
            _positionController.add(t);
          }
          final playing = data['playing'];
          if (playing is bool) {
            _playingController.add(playing);
          }
        case 'state':
          final playing = data['playing'];
          if (playing is bool) {
            _playingController.add(playing);
          }
        case 'error':
          final code = data['code'];
          _errorController.add('YouTube embed error ($code)');
      }
    } catch (_) {}
  }

  @override
  void loadVideo(String videoId) {
    if (_disposed) return;
    _videoId = videoId;
    if (_mounted) {
      _ytLoadVideo(_playerKey, videoId);
    }
  }

  @override
  void seekTo(double seconds, {bool play = true}) {
    if (_disposed) return;
    if (_mounted) {
      _ytSeekTo(_playerKey, seconds, play);
    }
  }

  @override
  void play() {
    if (_disposed || !_mounted) return;
    _ytPlay(_playerKey);
  }

  @override
  void pause() {
    if (_disposed || !_mounted) return;
    _ytPause(_playerKey);
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (_mounted) {
      try {
        _ytDestroy(_playerKey);
      } catch (_) {}
    }
    _positionController.close();
    _playingController.close();
    _errorController.close();
  }
}

LyriclyVideoController createLyriclyVideoController({required String videoId}) =>
    _WebLyriclyVideoController(videoId: videoId);

Widget buildLyriclyVideoView(LyriclyVideoController controller) {
  final webCtrl = controller as _WebLyriclyVideoController;
  return HtmlElementView(
    key: ValueKey(webCtrl.viewType),
    viewType: webCtrl.viewType,
    onPlatformViewCreated: (_) => webCtrl.ensureMounted(),
  );
}
