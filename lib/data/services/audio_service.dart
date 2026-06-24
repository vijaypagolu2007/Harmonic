import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class LiquidGlassAudioHandler extends BaseAudioHandler with QueueHandler {
  final AudioPlayer player = AudioPlayer();

  // Track repeat/shuffle locally so _buildState() can read them
  AudioServiceRepeatMode _repeatMode = AudioServiceRepeatMode.none;
  bool _shuffleEnabled = false;

  LiquidGlassAudioHandler() {
    // Use listen() instead of pipe() so we can call playbackState.add() freely
    player.playbackEventStream.listen(
      (event) => playbackState.add(_buildState(event)),
      onError: (Object e, StackTrace st) => print('Playback error: $e'),
    );

    // Keep mediaItem in sync with current queue index
    player.currentIndexStream.listen((index) {
      if (index != null && queue.value.isNotEmpty && index < queue.value.length) {
        mediaItem.add(queue.value[index]);
      } else {
        mediaItem.add(null);
      }
    });

    // Keep mediaItem duration in sync
    player.durationStream.listen((duration) {
      final item = mediaItem.value;
      if (item != null) {
        mediaItem.add(item.copyWith(duration: duration));
      }
    });
  }

  // ── Stream getters ─────────────────────────────────────────────────────────
  Stream<MediaItem?> get currentMediaItemStream => mediaItem;
  Stream<PlaybackState> get playbackStateStream => playbackState;
  Stream<Duration> get positionStream => player.positionStream;
  Stream<Duration?> get durationStream => player.durationStream;
  Stream<List<MediaItem>> get queueStream => queue;
  Stream<int?> get currentIndexStream => player.currentIndexStream;

  // ── Playback controls ──────────────────────────────────────────────────────
  @override
  Future<void> play() => player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> stop() async {
    await player.stop();
  }

  @override
  Future<void> skipToNext() => player.seekToNext();

  @override
  Future<void> skipToPrevious() => player.seekToPrevious();

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    await player.seek(Duration.zero, index: index);
  }

  void moveQueueItem(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= queue.value.length || newIndex < 0 || newIndex > queue.value.length) return;
    
    // 1. Update just_audio's playlist
    final audioSource = player.audioSource;
    if (audioSource is ConcatenatingAudioSource) {
      audioSource.move(oldIndex, newIndex);
    }

    // 2. Update audio_service's queue state
    final currentQueue = List<MediaItem>.from(queue.value);
    final item = currentQueue.removeAt(oldIndex);
    if (newIndex > oldIndex) {
      newIndex--; 
    }
    currentQueue.insert(newIndex, item);
    queue.add(currentQueue);
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    _repeatMode = repeatMode;
    final loopMode = switch (repeatMode) {
      AudioServiceRepeatMode.none => LoopMode.off,
      AudioServiceRepeatMode.one => LoopMode.one,
      AudioServiceRepeatMode.all => LoopMode.all,
      _ => LoopMode.off,
    };
    await player.setLoopMode(loopMode);
    // Broadcast updated state — safe because we use listen() not pipe()
    playbackState.add(_buildState(null));
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    _shuffleEnabled = shuffleMode == AudioServiceShuffleMode.all;
    await player.setShuffleModeEnabled(_shuffleEnabled);
    // Broadcast updated state
    playbackState.add(_buildState(null));
  }

  @override
  Future<void> playMediaItem(MediaItem item) async {
    try {
      queue.add([item]);
      mediaItem.add(item);
      final audioSource = AudioSource.uri(
        Uri.parse(item.extras?['filePath'] ?? ''),
        tag: item,
      );
      await player.setAudioSource(audioSource);
      play();
    } catch (e) {
      print('Error playing media item: $e');
    }
  }

  /// Load a playlist and start at [initialIndex].
  Future<void> setPlaylist(List<MediaItem> items, int initialIndex) async {
    queue.add(items);
    final playlist = ConcatenatingAudioSource(
      children: items
          .map((item) => AudioSource.uri(
                Uri.parse(item.extras?['filePath'] ?? ''),
                tag: item,
              ))
          .toList(),
    );
    try {
      await player.setAudioSource(playlist, initialIndex: initialIndex);
      play();
    } catch (e) {
      print('Error setting playlist: $e');
    }
  }

  /// Build a full PlaybackState including repeat/shuffle from local state.
  PlaybackState _buildState(PlaybackEvent? event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 3],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[player.processingState] ??
          AudioProcessingState.idle,
      playing: player.playing,
      updatePosition: player.position,
      bufferedPosition: player.bufferedPosition,
      speed: player.speed,
      queueIndex: event?.currentIndex ?? player.currentIndex,
      // Include repeat/shuffle so UI stays in sync
      repeatMode: _repeatMode,
      shuffleMode: _shuffleEnabled
          ? AudioServiceShuffleMode.all
          : AudioServiceShuffleMode.none,
    );
  }
}
