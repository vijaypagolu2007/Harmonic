import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import '../../data/services/audio_service.dart';
import '../entities/song.dart';
import '../entities/playback_state.dart';

final audioHandlerProvider = Provider<LiquidGlassAudioHandler?>((ref) => null);

/// Converts a MediaItem → Song, looking up full artwork from the allSongs cache.
Song _mediaItemToSong(MediaItem item, List<Song> allSongs) {
  // Try to find the matching Song (with artwork bytes) in the full library
  final match = allSongs.where((s) => s.id == item.id).firstOrNull;
  if (match != null) return match;

  // Fallback — no artwork available
  return Song(
    id: item.id,
    title: item.title,
    artist: item.artist ?? 'Unknown Artist',
    album: item.album ?? 'Unknown Album',
    duration: item.duration ?? Duration.zero,
    filePath: item.extras?['filePath'] ?? '',
    dateAdded: DateTime.now(),
    dateModified: DateTime.now(),
  );
}

final currentSongProvider = StreamProvider<Song?>((ref) {
  final handler = ref.watch(audioHandlerProvider);
  // WATCH the artwork cache so the stream re-creates when artworks load
  final allSongs = ref.watch(allSongsWithArtworkProvider);
  if (handler == null) return Stream.value(null);

  return handler.currentMediaItemStream.map((item) {
    if (item == null) return null;
    return _mediaItemToSong(item, allSongs);
  });
});

final playbackStateProvider = StreamProvider<PlaybackStateEntity>((ref) {
  final handler = ref.watch(audioHandlerProvider);
  if (handler == null) return Stream.value(const PlaybackStateEntity());

  return handler.playbackStateStream.map((state) => PlaybackStateEntity(
        isPlaying: state.playing,
        isBuffering: state.processingState == AudioProcessingState.buffering,
        isLoading: state.processingState == AudioProcessingState.loading,
        position: state.updatePosition,
        bufferedPosition: state.bufferedPosition,
        speed: state.speed,
        repeatMode: state.repeatMode.index,
        isShuffled: state.shuffleMode == AudioServiceShuffleMode.all,
      ));
});

final positionProvider = StreamProvider<Duration>((ref) {
  final handler = ref.watch(audioHandlerProvider);
  if (handler == null) return Stream.value(Duration.zero);
  return handler.positionStream;
});

final durationProvider = StreamProvider<Duration?>((ref) {
  final handler = ref.watch(audioHandlerProvider);
  if (handler == null) return Stream.value(null);
  return handler.durationStream;
});

final queueProvider = StreamProvider<List<Song>>((ref) {
  final handler = ref.watch(audioHandlerProvider);
  // WATCH the artwork cache here too
  final allSongs = ref.watch(allSongsWithArtworkProvider);
  if (handler == null) return Stream.value([]);

  return handler.queueStream.map((items) {
    return items.map((item) => _mediaItemToSong(item, allSongs)).toList();
  });
});

final audioPlayerProvider = Provider<AudioPlayer?>((ref) {
  final handler = ref.watch(audioHandlerProvider);
  return handler?.player;
});

final currentIndexProvider = StreamProvider<int?>((ref) {
  final handler = ref.watch(audioHandlerProvider);
  if (handler == null) return Stream.value(null);
  return handler.currentIndexStream;
});

/// Cache of all songs WITH artwork bytes — populated once by MusicRepository.
/// Allows providers above to look up artwork without re-fetching.
final allSongsWithArtworkProvider = StateProvider<List<Song>>((ref) => []);
