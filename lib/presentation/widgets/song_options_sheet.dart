import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/song.dart';
import '../../../domain/providers/playlist_provider.dart';
import 'liquid_glass/liquid_glass_container.dart';

void showSongOptionsSheet(BuildContext context, Song song) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return LiquidGlassContainer(
        borderRadius: 24,
        glassOpacity: 0.15,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Colors.white38,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add, color: Colors.white),
              title: const Text('Add to Playlist', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showAddToPlaylistDialog(context, song);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline, color: Colors.white),
              title: const Text('Song Info', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showSongInfoDialog(context, song);
              },
            ),
          ],
        ),
      );
    },
  );
}

void _showAddToPlaylistDialog(BuildContext context, Song song) {
  showDialog(
    context: context,
    builder: (context) {
      return Consumer(builder: (context, ref, child) {
        final playlistsAsync = ref.watch(playlistNotifierProvider);
        return AlertDialog(
          backgroundColor: Colors.black87,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Add to Playlist', style: TextStyle(color: Colors.white)),
          content: SizedBox(
            width: double.maxFinite,
            child: playlistsAsync.when(
              data: (playlists) {
                if (playlists.isEmpty) {
                  return const Text('No playlists available.', style: TextStyle(color: Colors.white54));
                }
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    final p = playlists[index];
                    return ListTile(
                      title: Text(p.name, style: const TextStyle(color: Colors.white)),
                      onTap: () {
                        ref.read(playlistNotifierProvider.notifier).addSongToPlaylist(p.id, song.id);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added to ${p.name}', style: const TextStyle(color: Colors.white)), backgroundColor: Colors.black87),
                        );
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => const Text('Error loading playlists', style: TextStyle(color: Colors.red)),
            ),
          ),
        );
      });
    },
  );
}

void _showSongInfoDialog(BuildContext context, Song song) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.black87,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Song Info', style: TextStyle(color: Colors.white)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Title: ${song.title}', style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 8),
          Text('Artist: ${song.artist}', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text('Album: ${song.album}', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text('Path: ${song.filePath}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}
