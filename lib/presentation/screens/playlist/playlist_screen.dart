import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/providers/audio_provider.dart';
import '../../../domain/providers/music_provider.dart';
import '../../../domain/providers/playlist_provider.dart';
import '../../../domain/providers/theme_provider.dart';
import '../../../data/repositories/playlist_repository.dart';

class PlaylistScreen extends ConsumerWidget {
  final Playlist playlist;

  const PlaylistScreen({super.key, required this.playlist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allSongsAsync = ref.watch(allSongsProvider);
    final dynamicTheme = ref.watch(dynamicThemeProvider);

    return Scaffold(
      backgroundColor: Colors.transparent, // Requires container background behind it or app shell
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              dynamicTheme.accent.withValues(alpha: 0.4),
              Colors.black,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, dynamicTheme),
              Expanded(
                child: allSongsAsync.when(
                  data: (allSongs) {
                    final playlistSongs = allSongs
                        .where((s) => playlist.songIds.contains(s.id))
                        .toList();

                    if (playlistSongs.isEmpty) {
                      return Center(
                        child: Text(
                          'No songs in this playlist yet.',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                        ),
                      );
                    }

                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 120),
                      itemCount: playlistSongs.length,
                      itemBuilder: (ctx, i) {
                        final song = playlistSongs[i];
                        return ListTile(
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white12,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.music_note, color: Colors.white54),
                          ),
                          title: Text(
                            song.displayTitle,
                            style: const TextStyle(color: Colors.white),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            song.displayArtist,
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: Colors.white54),
                            onPressed: () {
                              ref.read(playlistNotifierProvider.notifier).removeSongFromPlaylist(playlist.id, song.id);
                              Navigator.pop(context); // Pop back since we don't dynamically rebuild this instance immediately
                            },
                          ),
                          onTap: () {
                            final handler = ref.read(audioHandlerProvider);
                            handler?.setPlaylist(playlistSongs.map((s) => s.toMediaItem()).toList(), i);
                            handler?.play();
                          },
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
                  error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.white))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, DynamicTheme theme) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              playlist.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
