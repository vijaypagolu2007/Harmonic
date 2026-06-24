import 'dart:typed_data';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/entities/song.dart';

abstract class MusicRepository {
  Future<List<Song>> getAllSongs();
  Future<List<Song>> getSongsByAlbum(String album);
  Future<List<Song>> getSongsByArtist(String artist);
}

class MusicRepositoryImpl implements MusicRepository {
  final OnAudioQuery _audioQuery = OnAudioQuery();

  @override
  Future<List<Song>> getAllSongs() async {
    try {
      final bool permissionGranted = await _requestPermission();
      if (!permissionGranted) return [];

      final List<SongModel> localSongs = await _audioQuery.querySongs(
        sortType: SongSortType.TITLE,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );

      final validSongs = localSongs
          .where((s) => s.isMusic == true && (s.duration ?? 0) > 30000)
          .toList();

      // Fetch all artworks in parallel
      final artworks = await Future.wait(
        validSongs.map((s) => _fetchArtwork(s.id)),
      );

      return List.generate(validSongs.length, (i) {
        final s = validSongs[i];
        return Song(
          id: s.id.toString(),
          title: s.title,
          artist: s.artist == '<unknown>' ? 'Unknown Artist' : (s.artist ?? 'Unknown Artist'),
          album: s.album == '<unknown>' ? 'Unknown Album' : (s.album ?? 'Unknown Album'),
          duration: Duration(milliseconds: s.duration!),
          filePath: s.data,
          dateAdded: DateTime.fromMillisecondsSinceEpoch(
              (s.dateAdded ?? 0) * 1000),
          dateModified: DateTime.fromMillisecondsSinceEpoch(
              (s.dateModified ?? 0) * 1000),
          artwork: artworks[i],
        );
      });
    } catch (e) {
      print('Error fetching songs: $e');
      return [];
    }
  }

  Future<Uint8List?> _fetchArtwork(int songId) async {
    try {
      return await _audioQuery.queryArtwork(
        songId,
        ArtworkType.AUDIO,
        quality: 80,
        size: 300,
      );
    } catch (_) {
      return null;
    }
  }

  Future<bool> _requestPermission() async {
    if (await Permission.audio.request().isGranted) return true;
    if (await Permission.storage.request().isGranted) return true;
    return false;
  }

  @override
  Future<List<Song>> getSongsByAlbum(String album) async {
    final songs = await getAllSongs();
    return songs.where((s) => s.album == album).toList();
  }

  @override
  Future<List<Song>> getSongsByArtist(String artist) async {
    final songs = await getAllSongs();
    return songs.where((s) => s.artist == artist).toList();
  }
}
