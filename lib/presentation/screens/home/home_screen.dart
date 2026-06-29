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
import '../../widgets/song_options_sheet.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = ref.watch(allSongsProvider);
    final recentlyPlayed = ref.watch(recentlyPlayedProvider);
    final dynamicTheme = ref.watch(dynamicThemeProvider);

    return Scaffold(
      backgroundColor: Colors.transparent, // Let gradient show through
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: _buildHeader(context, dynamicTheme).animate(
              effects: [
                FadeEffect(duration: 500.ms),
                SlideEffect(
                  begin: const Offset(0, -0.08),
                  end: Offset.zero,
                  duration: 500.ms,
                  curve: Curves.easeOutCubic,
                ),
              ],
            ),
          ),

          // Recently Played carousel
          SliverToBoxAdapter(
            child: _buildSectionLabel('Recently Played', dynamicTheme),
          ),
          SliverToBoxAdapter(
            child: _buildHorizontalCarousel(recentlyPlayed, dynamicTheme, ref),
          ),

          // All Songs header
          SliverToBoxAdapter(
            child: _buildSectionLabel('All Songs', dynamicTheme),
          ),

          // Song list
          songs.when(
            data: (list) => SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _SongTile(
                  song: list[i],
                  index: i,
                  theme: dynamicTheme,
                  onTap: () => _play(ref, list, i),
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
                    style: const TextStyle(color: Colors.white54)),
              ),
            ),
          ),

          // Bottom spacing for nav bar + mini player
          const SliverToBoxAdapter(child: SizedBox(height: 180)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, DynamicTheme theme) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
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
                      'Music',
                      style: TextStyle(
                        fontFamily: AppTheme.fontRounded,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Your library',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                  child: const Icon(Icons.person_outline_rounded,
                      color: Colors.white70, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String title, DynamicTheme theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: -0.3,
        ),
      ),
    );
  }

  Widget _buildHorizontalCarousel(
      AsyncValue<List<Song>> songs, DynamicTheme theme, WidgetRef ref) {
    return SizedBox(
      height: 190,
      child: songs.when(
        data: (list) => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          physics: const BouncingScrollPhysics(),
          itemCount: list.length,
          itemBuilder: (ctx, i) => _CarouselCard(
            song: list[i],
            onTap: () => _play(ref, list, i),
          ).animate(
            delay: Duration(milliseconds: i * 40),
            effects: [
              FadeEffect(duration: 400.ms),
              SlideEffect(
                begin: const Offset(0.1, 0),
                end: Offset.zero,
                duration: 400.ms,
                curve: Curves.easeOutCubic,
              ),
            ],
          ),
        ),
        loading: () => const Center(
            child: CircularProgressIndicator(color: Colors.white54)),
        error: (_, __) => const SizedBox.shrink(),
      ),
    );
  }

  void _play(WidgetRef ref, List<Song> songs, int index) {
    final handler = ref.read(audioHandlerProvider);
    if (handler == null) return;
    handler.setPlaylist(songs.map((s) => s.toMediaItem()).toList(), index);
    handler.play();
  }
}

// ── Horizontal carousel card ──────────────────────────────────────────────
class _CarouselCard extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;

  const _CarouselCard({required this.song, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12, bottom: 4),
        child: LiquidGlassContainer(
          borderRadius: 18,
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Artwork
              SongArtwork(
                artwork: song.artwork,
                songTitle: song.displayTitle,
                size: 118,
                borderRadius: 12,
              ),
              const SizedBox(height: 8),
              Text(
                song.displayTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                song.displayArtist,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Song list tile ─────────────────────────────────────────────────────────
class _SongTile extends StatelessWidget {
  final Song song;
  final int index;
  final DynamicTheme theme;
  final VoidCallback onTap;

  const _SongTile({
    required this.song,
    required this.index,
    required this.theme,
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
            IconButton(
              icon: Icon(Icons.more_vert_rounded,
                  color: Colors.white.withValues(alpha: 0.3), size: 18),
              onPressed: () => showSongOptionsSheet(context, song),
            ),
          ],
        ),
      ),
    ).animate(
      delay: Duration(milliseconds: (index * 25).clamp(0, 400)),
      effects: [
        FadeEffect(duration: 300.ms),
        SlideEffect(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
          duration: 300.ms,
          curve: Curves.easeOut,
        ),
      ],
    );
  }
}
