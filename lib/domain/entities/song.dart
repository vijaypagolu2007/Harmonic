import 'dart:typed_data';
import 'package:audio_service/audio_service.dart';

class Song {
  final String id;
  final String title;
  final String artist;
  final String album;
  final Duration duration;
  final String filePath;
  final DateTime dateAdded;
  final DateTime dateModified;
  /// Raw JPEG/PNG bytes of the album artwork, or null if none.
  final Uint8List? artwork;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.filePath,
    required this.dateAdded,
    required this.dateModified,
    this.artwork,
  });

  String get displayTitle => title.isEmpty ? 'Unknown Title' : title;
  String get displayArtist => artist.isEmpty ? 'Unknown Artist' : artist;
  String get displayAlbum => album.isEmpty ? 'Unknown Album' : album;

  MediaItem toMediaItem() {
    return MediaItem(
      id: id,
      album: album,
      title: title,
      artist: artist,
      duration: duration,
      extras: {
        'filePath': filePath,
      },
    );
  }
}
