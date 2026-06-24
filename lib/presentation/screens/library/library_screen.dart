import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/song.dart';
import '../../../domain/providers/music_provider.dart';
import '../../../domain/providers/theme_provider.dart';
import '../../../domain/providers/audio_provider.dart';
import '../../widgets/liquid_glass/liquid_glass_container.dart';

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
    final dynamicTheme = ref.watch(dynamicThemeProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _buildHeader(dynamicTheme, songs),
          ),
          songs.when(
            data: (list) => SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _SongRow(
                  song: list[i],
                  index: i,
                  onTap: () => _play(list, i),
                ),
                childCount: list.length,
              ),
            ),
            loading: () => const SliverFillRemaining(
              child: Center(
                  child: CircularProgressIndicator(color: Colors.white54)),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(
                  child: Text('Error: $e',
                      style: const TextStyle(color: Colors.white54))),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 180)),
        ],
      ),
    );
  }

  Widget _buildHeader(DynamicTheme theme, AsyncValue<List<Song>> songs) {
    final count = songs.value?.length ?? 0;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: LiquidGlassContainer(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          borderRadius: AppConstants.cornerRadiusLarge,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Library',
                      style: const TextStyle(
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
      ),
    ).animate(
      effects: [
        FadeEffect(duration: 400.ms),
        SlideEffect(
          begin: const Offset(0, -0.06),
          end: Offset.zero,
          duration: 400.ms,
          curve: Curves.easeOutCubic,
        ),
      ],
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
