(function () {
  'use strict';

  var apiReady = !!(window.YT && window.YT.Player);
  var apiLoading = false;
  var readyQueue = [];
  var instances = {};

  function ensureApi(cb) {
    if (apiReady && window.YT && window.YT.Player) {
      cb();
      return;
    }
    readyQueue.push(cb);
    if (apiLoading) return;
    apiLoading = true;

    var prevReady = window.onYouTubeIframeAPIReady;
    window.onYouTubeIframeAPIReady = function () {
      apiReady = true;
      if (typeof prevReady === 'function') {
        try { prevReady(); } catch (_) {}
      }
      var q = readyQueue.splice(0, readyQueue.length);
      for (var i = 0; i < q.length; i++) {
        try { q[i](); } catch (_) {}
      }
    };

    var existing = document.querySelector('script[src*="youtube.com/iframe_api"]');
    if (!existing) {
      var tag = document.createElement('script');
      tag.src = 'https://www.youtube.com/iframe_api';
      tag.async = true;
      document.head.appendChild(tag);
    }
  }

  function emit(inst, payload) {
    if (!inst || inst.destroyed || typeof inst.onEvent !== 'function') return;
    try {
      inst.onEvent(JSON.stringify(payload));
    } catch (_) {}
  }

  function applyIframeAttrs(container) {
    var iframe = container && container.querySelector('iframe');
    if (!iframe) return;
    iframe.style.width = '100%';
    iframe.style.height = '100%';
    iframe.style.border = '0';
    iframe.style.display = 'block';
    iframe.setAttribute('allowfullscreen', '');
    iframe.setAttribute('referrerpolicy', 'strict-origin-when-cross-origin');
    iframe.setAttribute(
      'allow',
      'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share'
    );
  }

  function startPoller(inst) {
    if (inst.timer) clearInterval(inst.timer);
    inst.timer = setInterval(function () {
      if (inst.destroyed || !inst.player || !inst.ready) return;
      try {
        var state =
          typeof inst.player.getPlayerState === 'function'
            ? inst.player.getPlayerState()
            : -1;
        var time =
          typeof inst.player.getCurrentTime === 'function'
            ? inst.player.getCurrentTime()
            : 0;
        var playing = state === 1;
        if (playing !== inst.lastPlaying) {
          inst.lastPlaying = playing;
          emit(inst, { type: 'state', playing: playing, state: state });
        }
        if (
          typeof time === 'number' &&
          !isNaN(time) &&
          (playing || Math.abs(time - inst.lastTime) >= 0.12)
        ) {
          if (Math.abs(time - inst.lastTime) >= 0.1 || playing) {
            inst.lastTime = time;
            emit(inst, { type: 'time', time: time, playing: playing });
          }
        }
      } catch (_) {}
    }, 200);
  }

  function mount(playerKey, containerEl, videoId, onEvent) {
    destroy(playerKey);

    var inst = {
      key: playerKey,
      container: containerEl,
      videoId: videoId,
      onEvent: onEvent,
      player: null,
      ready: false,
      destroyed: false,
      timer: null,
      lastTime: -1,
      lastPlaying: false,
      pendingSeek: null,
      pendingPlay: false,
      pendingVideoId: null,
    };
    instances[playerKey] = inst;

    containerEl.innerHTML = '';
    var slot = document.createElement('div');
    slot.id = 'lyricly-yt-slot-' + playerKey;
    slot.style.width = '100%';
    slot.style.height = '100%';
    containerEl.appendChild(slot);

    ensureApi(function () {
      if (inst.destroyed) return;
      if (!document.body.contains(containerEl)) {
        // Wait a frame if Flutter attaches the platform view right after creation
        requestAnimationFrame(function () {
          if (!inst.destroyed) createPlayer(inst, slot);
        });
        return;
      }
      createPlayer(inst, slot);
    });
  }

  function createPlayer(inst, slot) {
    try {
      var playerVars = {
        enablejsapi: 1,
        playsinline: 1,
        rel: 0,
        iv_load_policy: 3,
        cc_load_policy: 0,
        controls: 1,
        fs: 1,
      };
      if (window.location && window.location.origin && window.location.origin !== 'null') {
        playerVars.origin = window.location.origin;
      }

      inst.player = new window.YT.Player(slot, {
        host: 'https://www.youtube.com',
        width: '100%',
        height: '100%',
        videoId: inst.pendingVideoId || inst.videoId,
        playerVars: playerVars,
        events: {
          onReady: function () {
            if (inst.destroyed) return;
            inst.ready = true;
            applyIframeAttrs(inst.container);
            startPoller(inst);
            emit(inst, { type: 'ready' });

            if (inst.pendingVideoId && inst.pendingVideoId !== inst.videoId) {
              inst.videoId = inst.pendingVideoId;
              inst.pendingVideoId = null;
              try { inst.player.cueVideoById(inst.videoId); } catch (_) {}
            }
            if (inst.pendingSeek !== null) {
              var s = inst.pendingSeek;
              var shouldPlay = inst.pendingPlay;
              inst.pendingSeek = null;
              inst.pendingPlay = false;
              try {
                inst.player.seekTo(s, true);
                if (shouldPlay) inst.player.playVideo();
              } catch (_) {}
            }
          },
          onStateChange: function (e) {
            if (inst.destroyed) return;
            var playing = e.data === 1;
            inst.lastPlaying = playing;
            emit(inst, { type: 'state', playing: playing, state: e.data });
            if (inst.player && typeof inst.player.getCurrentTime === 'function') {
              try {
                var t = inst.player.getCurrentTime();
                if (typeof t === 'number' && !isNaN(t)) {
                  inst.lastTime = t;
                  emit(inst, { type: 'time', time: t, playing: playing });
                }
              } catch (_) {}
            }
          },
          onError: function (e) {
            if (inst.destroyed) return;
            emit(inst, { type: 'error', code: e.data });
          },
        },
      });
      applyIframeAttrs(inst.container);
    } catch (err) {
      emit(inst, { type: 'error', code: -1, message: String(err) });
    }
  }

  function loadVideo(playerKey, videoId) {
    var inst = instances[playerKey];
    if (!inst || inst.destroyed) return;
    inst.lastTime = -1;
    inst.lastPlaying = false;
    if (inst.ready && inst.player && typeof inst.player.cueVideoById === 'function') {
      inst.videoId = videoId;
      try { inst.player.cueVideoById(videoId); } catch (_) {}
    } else {
      inst.pendingVideoId = videoId;
    }
  }

  function seekTo(playerKey, seconds, shouldPlay) {
    var inst = instances[playerKey];
    if (!inst || inst.destroyed) return;
    if (inst.ready && inst.player && typeof inst.player.seekTo === 'function') {
      try {
        inst.player.seekTo(seconds, true);
        if (shouldPlay && typeof inst.player.playVideo === 'function') {
          inst.player.playVideo();
        }
      } catch (_) {}
    } else {
      inst.pendingSeek = seconds;
      inst.pendingPlay = !!shouldPlay;
    }
  }

  function play(playerKey) {
    var inst = instances[playerKey];
    if (!inst || inst.destroyed || !inst.ready || !inst.player) return;
    try { inst.player.playVideo(); } catch (_) {}
  }

  function pause(playerKey) {
    var inst = instances[playerKey];
    if (!inst || inst.destroyed || !inst.ready || !inst.player) return;
    try { inst.player.pauseVideo(); } catch (_) {}
  }

  function destroy(playerKey) {
    var inst = instances[playerKey];
    if (!inst) return;
    inst.destroyed = true;
    if (inst.timer) {
      clearInterval(inst.timer);
      inst.timer = null;
    }
    if (inst.player && typeof inst.player.destroy === 'function') {
      try { inst.player.destroy(); } catch (_) {}
    }
    delete instances[playerKey];
  }

  window.LyriclyYT = {
    mount: mount,
    loadVideo: loadVideo,
    seekTo: seekTo,
    play: play,
    pause: pause,
    destroy: destroy,
  };
})();
