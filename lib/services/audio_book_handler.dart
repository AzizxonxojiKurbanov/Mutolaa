import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mutolaa/presenter/home/widgets/CategoryUI.dart';
import 'package:mutolaa/presenter/player/LastPlayedAudio.dart';

late AudioBookHandler audioBookHandler;

Future<void> initializeAudioService() async {
  final session = await AudioSession.instance;
  await session.configure(AudioSessionConfiguration.speech());

  audioBookHandler = await AudioService.init(
    builder: AudioBookHandler.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'uz.kurbanov.mutolaa.audio',
      androidNotificationChannelName: 'Audiobook playback',
      androidNotificationChannelDescription: 'Mutolaa audiobook controls',
      androidNotificationOngoing: false,
      androidStopForegroundOnPause: false,
    ),
  );
}

class AudioBookHandler extends BaseAudioHandler with SeekHandler {
  AudioBookHandler() {
    _player.playbackEventStream.map(_transformEvent).pipe(playbackState);
    _durationSubscription = _player.durationStream.listen((duration) {
      final item = mediaItem.value;
      if (item != null && duration != null && item.duration != duration) {
        mediaItem.add(item.copyWith(duration: duration));
      }
    });
    _positionSubscription = _player.positionStream.listen((position) {
      final duration = _player.duration;
      if (duration == null || duration.inMilliseconds <= 0) {
        return;
      }

      LastPlayedAudio.setPosition(
        (position.inMilliseconds / duration.inMilliseconds)
            .clamp(0.0, 1.0)
            .toDouble(),
      );
    });
  }

  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  String? _currentBookId;
  bool _notificationStopped = true;

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Duration? get duration => _player.duration;
  bool get playing => _player.playing;

  Future<Duration?> loadBook(BookUI book, {double initialProgress = 0}) async {
    if (book.audioUrl.isEmpty) {
      throw const AudioBookException('Audio fayl topilmadi.');
    }

    _notificationStopped = false;
    LastPlayedAudio.setBook(book);

    if (_currentBookId != book.id) {
      _currentBookId = book.id;
      mediaItem.add(
        MediaItem(
          id: book.audioUrl,
          album: 'Mutolaa',
          title: book.title,
          artist: book.author,
          artUri: _artUri(book.imageUrl),
        ),
      );

      final duration = await _player.setAudioSource(
        AudioSource.uri(Uri.parse(book.audioUrl)),
      );

      if (duration != null && initialProgress > 0) {
        final target = Duration(
          milliseconds: (duration.inMilliseconds * initialProgress).round(),
        );
        await _player.seek(target);
      }
    }

    await play();
    return _player.duration;
  }

  Uri? _artUri(String value) {
    final uri = Uri.tryParse(value);
    return uri != null && uri.hasScheme ? uri : null;
  }

  @override
  Future<void> play() async {
    _notificationStopped = false;
    await _player.play();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    _notificationStopped = true;
    await _player.stop();
    playbackState.add(
      playbackState.value.copyWith(
        controls: const [],
        androidCompactActionIndices: const [],
        processingState: AudioProcessingState.idle,
        playing: false,
      ),
    );
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
    final controls = _notificationStopped
        ? const <MediaControl>[]
        : <MediaControl>[
            _player.playing ? MediaControl.pause : MediaControl.play,
          ];

    return PlaybackState(
      controls: controls,
      systemActions: const {MediaAction.seek},
      androidCompactActionIndices: _notificationStopped ? const [] : const [0],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
    );
  }

  Future<void> dispose() async {
    await _durationSubscription?.cancel();
    await _positionSubscription?.cancel();
    await _player.dispose();
  }
}

class AudioBookException implements Exception {
  final String message;

  const AudioBookException(this.message);

  @override
  String toString() => message;
}
