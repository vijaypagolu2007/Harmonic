import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/repositories/music_repository.dart';
import '../entities/song.dart';
import '../providers/audio_provider.dart';

final musicRepositoryProvider = Provider<MusicRepository>((ref) {
  return MusicRepositoryImpl();
});

final allSongsProvider = FutureProvider<List<Song>>((ref) async {
  final repo = ref.watch(musicRepositoryProvider);
  final songs = await repo.getAllSongs();
  // Populate the artwork cache so audio providers can look up artwork by ID
  ref.read(allSongsWithArtworkProvider.notifier).state = songs;
  return songs;
});

final songsByAlbumProvider = FutureProvider.family<List<Song>, String>((ref, album) async {
  final repo = ref.watch(musicRepositoryProvider);
  return await repo.getSongsByAlbum(album);
});

final songsByArtistProvider = FutureProvider.family<List<Song>, String>((ref, artist) async {
  final repo = ref.watch(musicRepositoryProvider);
  return await repo.getSongsByArtist(artist);
});

class RecentlyPlayedNotifier extends StateNotifier<AsyncValue<List<Song>>> {
  RecentlyPlayedNotifier(this.ref) : super(const AsyncValue.loading()) {
    _load();
    // Re-resolve history IDs whenever the song library finishes loading
    ref.listen<AsyncValue<List<Song>>>(allSongsProvider, (_, next) {
      if (next.hasValue) _updateState();
    });
  }

  final Ref ref;
  static const _key = 'recently_played_ids';
  List<String> _historyIds = [];

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _historyIds = prefs.getStringList(_key) ?? [];
    _updateState();
  }

  void _updateState() {
    final songsAsync = ref.read(allSongsProvider);
    songsAsync.whenData((songs) {
      if (songs.isEmpty) {
        state = const AsyncValue.data([]);
        return;
      }
      final songMap = {for (final song in songs) song.id: song};
      final loaded = _historyIds.map((id) => songMap[id]).whereType<Song>().toList();
      state = AsyncValue.data(loaded);
    });
  }

  Future<void> addSong(Song song) async {
    _historyIds.remove(song.id);
    _historyIds.insert(0, song.id);
    if (_historyIds.length > 50) _historyIds.removeLast();
    _updateState();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _historyIds);
  }

  Future<void> clear() async {
    _historyIds.clear();
    state = const AsyncValue.data([]);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

final recentlyPlayedProvider =
    StateNotifierProvider<RecentlyPlayedNotifier, AsyncValue<List<Song>>>(
  (ref) => RecentlyPlayedNotifier(ref),
);

final mostPlayedProvider = StateProvider<List<Song>>((ref) => []);
final favoritesProvider = StateProvider<List<Song>>((ref) => []);

final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredSongsProvider = Provider<AsyncValue<List<Song>>>((ref) {
  final songsAsync = ref.watch(allSongsProvider);
  final query = ref.watch(searchQueryProvider);
  
  if (query.isEmpty) return songsAsync;
  
  return songsAsync.when(
    data: (songs) => AsyncValue.data(
      songs.where((s) => 
        s.title.toLowerCase().contains(query.toLowerCase()) ||
        s.artist.toLowerCase().contains(query.toLowerCase()) ||
        s.album.toLowerCase().contains(query.toLowerCase())
      ).toList(),
    ),
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
  );
});
