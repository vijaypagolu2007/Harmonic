import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/providers/audio_provider.dart';
import '../../../domain/providers/theme_provider.dart';
import '../../screens/now_playing/now_playing_screen.dart';
import '../liquid_glass/liquid_glass_container.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentSongProvider);
    final playbackState = ref.watch(playbackStateProvider);
    final dynamicTheme = ref.watch(dynamicThemeProvider);

    final song = currentSong.value;
    if (song == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => _openNowPlaying(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: LiquidGlassContainer(
          borderRadius: AppConstants.cornerRadius,
          glassOpacity: 0.18,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shadows: [
            BoxShadow(
              color: dynamicTheme.accent.withValues(alpha: 0.2),
              blurRadius: 24,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 2),
            ),
          ],
          child: Row(
            children: [
              // Artwork
              Hero(
                tag: 'artwork_${song.id}',
                child: SongArtwork(
                  artwork: song.artwork,
                  songTitle: song.displayTitle,
                  size: 46,
                  borderRadius: 10,
                ),
              ),
              const SizedBox(width: 12),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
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
                      song.displayArtist,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Controls
              _MiniControl(
                icon: playbackState.value?.isPlaying ?? false
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                onTap: () {
                  final handler = ref.read(audioHandlerProvider);
                  if (playbackState.value?.isPlaying ?? false) {
                    handler?.pause();
                  } else {
                    handler?.play();
                  }
                },
              ),
              const SizedBox(width: 4),
              _MiniControl(
                icon: Icons.skip_next_rounded,
                onTap: () => ref.read(audioHandlerProvider)?.skipToNext(),
              ),
            ],
          ),
        ),
      ),
    ).animate(
      effects: [
        SlideEffect(
          begin: const Offset(0, 1),
          end: Offset.zero,
          duration: 400.ms,
          curve: Curves.easeOutCubic,
        ),
        FadeEffect(duration: 300.ms),
      ],
    );
  }

  void _openNowPlaying(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const NowPlayingScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeOutCubic))
                .animate(animation),
            child: child,
          );
        },
        transitionDuration: AppConstants.longDuration,
      ),
    );
  }
}

class _MiniControl extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MiniControl({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.1),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
