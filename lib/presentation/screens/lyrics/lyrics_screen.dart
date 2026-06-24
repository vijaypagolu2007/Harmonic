import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/song.dart';
import '../../../domain/providers/audio_provider.dart';
import '../../../domain/providers/theme_provider.dart';

class LyricsScreen extends ConsumerStatefulWidget {
  const LyricsScreen({super.key});

  @override
  ConsumerState<LyricsScreen> createState() => _LyricsScreenState();
}

class _LyricsScreenState extends ConsumerState<LyricsScreen> {
  final ScrollController _scrollController = ScrollController();
  int _currentLineIndex = 0;

  bool _isLoading = true;
  List<LyricLineData> _lyrics = [];
  String? _lastSongId;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchLyrics(Song song) async {
    setState(() {
      _isLoading = true;
      _lyrics = [];
      _lastSongId = song.id;
    });

    try {
      final httpClient = HttpClient();
      httpClient.connectionTimeout = const Duration(seconds: 10);
      final request = await httpClient.getUrl(Uri.parse(
          'https://api.lyrics.ovh/v1/${Uri.encodeComponent(song.displayArtist)}/${Uri.encodeComponent(song.displayTitle)}'));
      final response = await request.close();
      if (response.statusCode == 200) {
        final responseBody = await response.transform(utf8.decoder).join();
        final data = json.decode(responseBody);
        final lyricsText = data['lyrics'] as String?;
        if (lyricsText != null && lyricsText.isNotEmpty) {
          final lines = lyricsText.split('\n');
          setState(() {
            _lyrics = lines.map((l) => LyricLineData(l.trim(), Duration.zero)).toList();
            _isLoading = false;
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('Failed to load lyrics: $e');
    }

    // Failed or empty
    if (mounted && _lastSongId == song.id) {
      setState(() {
        _lyrics = [LyricLineData("No lyrics found for this song.", Duration.zero)];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = ref.watch(currentSongProvider);
    final dynamicTheme = ref.watch(dynamicThemeProvider);

    // Fetch if song changed
    if (currentSong.value != null && currentSong.value!.id != _lastSongId) {
      // Trigger fetch asynchronously after build
      Future.microtask(() => _fetchLyrics(currentSong.value!));
    }

    // We don't have timestamps for online lyrics, so we just display them statically.
    _currentLineIndex = -1;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(dynamicTheme),
            
            // Lyrics content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                      itemCount: _lyrics.length,
                      itemBuilder: (context, index) {
                        final line = _lyrics[index];
                        return _buildLyricLine(
                          line: line.text,
                          isActive: false, // all same style
                          isPast: false,
                          theme: dynamicTheme,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(DynamicTheme theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.close_rounded, color: theme.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              'Lyrics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: theme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 48), // Balance
        ],
      ),
    );
  }

  Widget _buildLyricLine({
    required String line,
    required bool isActive,
    required bool isPast,
    required DynamicTheme theme,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 300),
        style: TextStyle(
          fontSize: isActive ? 24 : 20,
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          color: isActive 
              ? theme.textPrimary 
              : isPast 
                  ? theme.textTertiary 
                  : theme.textSecondary.withValues(alpha: 0.7),
          height: 1.5,
        ),
        child: Text(line, textAlign: TextAlign.center),
      ),
    );
  }

  int _getCurrentLineIndex(List<LyricLineData> lyrics, Duration position) {
    return -1;
  }
}

class LyricLineData {
  final String text;
  final Duration timestamp;
  
  LyricLineData(this.text, this.timestamp);
}
