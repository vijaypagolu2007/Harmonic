import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/song.dart';
import '../../../data/repositories/playlist_repository.dart';
import '../../../domain/providers/music_provider.dart';
import '../../../domain/providers/theme_provider.dart';
import '../../../domain/providers/audio_provider.dart';
import '../../../domain/providers/playlist_provider.dart';
import '../../widgets/liquid_glass/liquid_glass_container.dart';
import '../../widgets/song_options_sheet.dart';
import '../playlist/playlist_screen.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final songs = ref.watch(allSongsProvider);
    final playlists = ref.watch(playlistNotifierProvider);
    final dynamicTheme = ref.watch(dynamicThemeProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(dynamicTheme, songs.value?.length ?? 0),
            TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white54,
              indicatorWeight: 3,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold),
              tabs: const [
                Tab(text: 'Songs'),
                Tab(text: 'Playlists'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildSongsList(songs, dynamicTheme),
                  _buildPlaylistsTab(playlists, dynamicTheme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSongsList(AsyncValue<List<Song>> songs, DynamicTheme theme) {
    return songs.when(
      data: (list) => ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 180, top: 10),
        itemCount: list.length,
        itemBuilder: (ctx, i) => _SongRow(
          song: list[i],
          index: i,
          onTap: () => _play(list, i),
        ),
      ),
      loading: () => const Center(
          child: CircularProgressIndicator(color: Colors.white54)),
      error: (e, _) => Center(
          child: Text('Error: $e',
              style: const TextStyle(color: Colors.white54))),
    );
  }

  Widget _buildPlaylistsTab(AsyncValue<List<Playlist>> playlistsAsync, DynamicTheme theme) {
    final hasSong = ref.watch(currentSongProvider).value != null;
    // navBar(72) + miniPlayer(72 when visible) + margin(16)
    final fabBottom = hasSong ? 72.0 + 72.0 + 16.0 : 72.0 + 16.0;

    return Stack(
      children: [
        playlistsAsync.when(
          data: (playlists) {
            if (playlists.isEmpty) {
              return Center(
                child: Text(
                  'No playlists yet.\nCreate one to get started!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 16),
                ),
              );
            }
            return GridView.builder(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 20, 16, fabBottom + 80),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.0,
              ),
              itemCount: playlists.length,
              itemBuilder: (context, index) {
                final playlist = playlists[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlaylistScreen(playlist: playlist),
                      ),
                    );
                  },
                  child: LiquidGlassContainer(
                    borderRadius: 20,
                    glassOpacity: 0.1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.queue_music_rounded, size: 48, color: Colors.white70),
                        const SizedBox(height: 12),
                        Text(
                          playlist.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${playlist.songIds.length} songs',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.1);
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator(color: Colors.white54)),
          error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.white))),
        ),
        Positioned(
          bottom: fabBottom,
          right: 24,
          child: FloatingActionButton(
            backgroundColor: theme.accent,
            child: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _showCreatePlaylistDialog(context),
          ),
        ),
      ],
    );
  }

  Future<void> _showCreatePlaylistDialog(BuildContext context) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black87,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('New Playlist', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Playlist name',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
            enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white54)),
            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                ref.read(playlistNotifierProvider.notifier).createPlaylist(name);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Create', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(DynamicTheme theme, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        child: LiquidGlassContainer(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          borderRadius: AppConstants.cornerRadiusLarge,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Library',
                      style: TextStyle(
                        fontFamily: AppTheme.fontRounded,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      '$count songs on device',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.library_music_rounded,
                  color: Colors.white.withValues(alpha: 0.5), size: 32),
            ],
          ),
        ),
    );
  }

  void _play(List<Song> songs, int index) {
    final handler = ref.read(audioHandlerProvider);
    if (handler == null) return;
    handler.setPlaylist(songs.map((s) => s.toMediaItem()).toList(), index);
    handler.play();
  }
}

class _SongRow extends StatelessWidget {
  final Song song;
  final int index;
  final VoidCallback onTap;

  const _SongRow({
    required this.song,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: LiquidGlassContainer(
        borderRadius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        glassOpacity: 0.07,
        child: Row(
          children: [
            SongArtwork(
              artwork: song.artwork,
              songTitle: song.displayTitle,
              size: 52,
              borderRadius: 10,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.displayTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${song.displayArtist} · ${song.displayAlbum}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.more_vert_rounded,
                  color: Colors.white.withValues(alpha: 0.3), size: 18),
              onPressed: () => showSongOptionsSheet(context, song),
            ),
            const SizedBox(width: 8),
            Text(
              _formatDuration(song.duration),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.35),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    ).animate(
      delay: Duration(milliseconds: (index * 20).clamp(0, 300)),
      effects: [
        FadeEffect(duration: 300.ms),
        SlideEffect(
          begin: const Offset(0.04, 0),
          end: Offset.zero,
          duration: 300.ms,
          curve: Curves.easeOut,
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
