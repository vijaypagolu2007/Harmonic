import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/playlist_repository.dart';

final playlistRepositoryProvider = Provider<PlaylistRepository>((ref) {
  return PlaylistRepository();
});

final playlistsProvider = FutureProvider<List<Playlist>>((ref) async {
  final repo = ref.watch(playlistRepositoryProvider);
  return await repo.getPlaylists();
});

class PlaylistNotifier extends StateNotifier<AsyncValue<List<Playlist>>> {
  final PlaylistRepository _repository;

  PlaylistNotifier(this._repository) : super(const AsyncValue.loading()) {
    refresh();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final playlists = await _repository.getPlaylists();
      state = AsyncValue.data(playlists);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createPlaylist(String name) async {
    await _repository.createPlaylist(name);
    await refresh();
  }

  Future<void> addSongToPlaylist(String playlistId, String songId) async {
    await _repository.addSongToPlaylist(playlistId, songId);
    await refresh();
  }

  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    await _repository.removeSongFromPlaylist(playlistId, songId);
    await refresh();
  }

  Future<void> deletePlaylist(String playlistId) async {
    await _repository.deletePlaylist(playlistId);
    await refresh();
  }
}

final playlistNotifierProvider = StateNotifierProvider<PlaylistNotifier, AsyncValue<List<Playlist>>>((ref) {
  return PlaylistNotifier(ref.watch(playlistRepositoryProvider));
});
