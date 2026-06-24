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

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final songs = ref.watch(allSongsProvider);
    final dynamicTheme = ref.watch(dynamicThemeProvider);

    final filtered = songs.value
            ?.where((s) =>
                _query.isEmpty ||
                s.displayTitle.toLowerCase().contains(_query.toLowerCase()) ||
                s.displayArtist.toLowerCase().contains(_query.toLowerCase()) ||
                s.displayAlbum.toLowerCase().contains(_query.toLowerCase()))
            .toList() ??
        [];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildSearchHeader(dynamicTheme)),
          if (_query.isEmpty && filtered.isEmpty)
            SliverToBoxAdapter(child: _buildPrompt())
          else if (filtered.isEmpty)
            SliverToBoxAdapter(child: _buildNoResults())
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _ResultTile(
                  song: filtered[i],
                  index: i,
                  onTap: () => _play(filtered, i),
                ),
                childCount: filtered.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 180)),
        ],
      ),
    );
  }

  Widget _buildSearchHeader(DynamicTheme theme) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                'Search',
                style: TextStyle(
                  fontFamily: AppTheme.fontRounded,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            LiquidGlassContainer(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              borderRadius: 32,
              child: Row(
                children: [
                  const Icon(Icons.search_rounded,
                      color: Colors.white54, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onChanged: (v) => setState(() => _query = v),
                      style:
                          const TextStyle(color: Colors.white, fontSize: 16),
                      cursorColor: Colors.white,
                      decoration: InputDecoration(
                        hintText: 'Songs, artists, albums...',
                        hintStyle:
                            TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                      child: Icon(Icons.close_rounded,
                          color: Colors.white.withValues(alpha: 0.5), size: 20),
                    ),
                ],
              ),
            ),
          ],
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

  Widget _buildPrompt() {
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Column(
        children: [
          Icon(Icons.search_rounded,
              size: 80, color: Colors.white.withValues(alpha: 0.15)),
          const SizedBox(height: 16),
          const Text(
            'Search your music',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white54,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Find songs by title, artist or album',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.35), fontSize: 14),
          ),
        ],
      ).animate(effects: [FadeEffect(duration: 500.ms, delay: 200.ms)]),
    );
  }

  Widget _buildNoResults() {
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Column(
        children: [
          Icon(Icons.music_off_rounded,
              size: 70, color: Colors.white.withValues(alpha: 0.15)),
          const SizedBox(height: 16),
          Text(
            'No results for "$_query"',
            style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white54),
          ),
        ],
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

class _ResultTile extends StatelessWidget {
  final Song song;
  final int index;
  final VoidCallback onTap;

  const _ResultTile(
      {required this.song, required this.index, required this.onTap});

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
              size: 50,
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
            GestureDetector(
              onTap: onTap,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
                child: const Icon(Icons.play_arrow_rounded,
                    color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    ).animate(
      delay: Duration(milliseconds: (index * 25).clamp(0, 300)),
      effects: [
        FadeEffect(duration: 250.ms),
        SlideEffect(
          begin: const Offset(0.04, 0),
          end: Offset.zero,
          duration: 250.ms,
          curve: Curves.easeOut,
        ),
      ],
    );
  }
}
