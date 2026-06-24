import 'package:flutter_riverpod/flutter_riverpod.dart';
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

final recentlyPlayedProvider = StateProvider<List<Song>>((ref) => []);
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
