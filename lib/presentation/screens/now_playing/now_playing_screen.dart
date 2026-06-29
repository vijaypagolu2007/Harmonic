import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:audio_service/audio_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/extensions/color_extensions.dart';
import '../../../domain/entities/song.dart';
import '../../../domain/entities/playback_state.dart';
import '../../../domain/providers/audio_provider.dart';
import '../../../domain/providers/music_provider.dart';
import '../../../domain/providers/sleep_timer_provider.dart';
import '../../../domain/providers/theme_provider.dart';
import '../../widgets/liquid_glass/liquid_glass_container.dart';
import '../../widgets/liquid_glass/liquid_glass_button.dart';
import '../../widgets/song_options_sheet.dart';
import '../lyrics/lyrics_screen.dart';
import '../queue/queue_screen.dart';

/// Silver color constants used throughout the player UI
const _silver = Color(0xFFE8E8EC);
const _silverDim = Color(0xFFAAAAAF);
const _silverGlow = Color(0xFFCCCCDD);

class NowPlayingScreen extends ConsumerStatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  ConsumerState<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends ConsumerState<NowPlayingScreen>
    with TickerProviderStateMixin {
  late AnimationController _artworkController;

  @override
  void initState() {
    super.initState();
    _artworkController = AnimationController(
      vsync: this,
      duration: AppConstants.springDuration,
    )..forward();
  }

  @override
  void dispose() {
    _artworkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = ref.watch(currentSongProvider);
    final playbackState = ref.watch(playbackStateProvider);
    final dynamicTheme = ref.watch(dynamicThemeProvider);
    final position = ref.watch(positionProvider);
    final duration = ref.watch(durationProvider);
    final song = currentSong.value;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // IgnorePointer: background must never eat touch events
          IgnorePointer(child: _buildBackground(song, dynamicTheme)),

          // Player content
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(song),
                Expanded(flex: 5, child: _buildArtwork(song)),
                _buildSongInfo(song),
                _buildProgressBar(
                  position.value ?? Duration.zero,
                  duration.value ?? Duration.zero,
                ),
                _buildMainControls(playbackState.value),
                _buildSecondaryControls(playbackState.value),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Full-screen blurred album-art gradient background
  Widget _buildBackground(Song? song, DynamicTheme theme) {
    return SizedBox.expand(
      child: Stack(
        children: [
          // Base dark gradient
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.4,
                colors: [
                  theme.accent.withValues(alpha: 0.22),
                  theme.background,
                  theme.background,
                ],
              ),
            ),
          ),
          // Soft colour blobs
          Positioned(
            top: -60,
            left: -40,
            child: _Blob(
              color: theme.vibrant.withValues(alpha: 0.18),
              size: 280,
            ),
          ),
          Positioned(
            bottom: 100,
            right: -60,
            child: _Blob(
              color: theme.muted.withValues(alpha: 0.15),
              size: 220,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(Song? song) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Down arrow — dismiss
          _SilverIconBtn(
            icon: Icons.keyboard_arrow_down_rounded,
            size: 32,
            onTap: () => Navigator.of(context).pop(),
          ),
          Text(
            'Now Playing',
            style: TextStyle(
              color: _silver.withValues(alpha: 0.7),
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          // Options menu
          _SilverIconBtn(
            icon: Icons.more_horiz_rounded,
            size: 24,
            onTap: () {
              if (song != null) {
                showSongOptionsSheet(context, song);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildArtwork(Song? song) {
    return Hero(
      tag: 'artwork_${song?.id ?? 'empty'}',
      child: AnimatedBuilder(
        animation: _artworkController,
        builder: (context, _) {
          final scale = 0.82 + (0.18 * _artworkController.value);
          final rotation = sin(_artworkController.value * pi) * 0.018;
          return Transform.scale(
            scale: scale,
            child: Transform.rotate(
              angle: rotation,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(AppConstants.cornerRadiusLarge),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: 48,
                      spreadRadius: 4,
                      offset: const Offset(0, 24),
                    ),
                    BoxShadow(
                      color: _silverGlow.withValues(alpha: 0.08),
                      blurRadius: 24,
                      spreadRadius: -4,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius:
                      BorderRadius.circular(AppConstants.cornerRadiusLarge),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: SongArtwork(
                      artwork: song?.artwork,
                      songTitle: song?.displayTitle ?? '',
                      size: double.infinity,
                      borderRadius: AppConstants.cornerRadiusLarge,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ).animate(effects: [
      FadeEffect(duration: 400.ms, curve: Curves.easeOut),
      SlideEffect(
        begin: const Offset(0, 0.08),
        end: Offset.zero,
        duration: 500.ms,
        curve: Curves.easeOutCubic,
      ),
    ]);
  }

  Widget _buildSongInfo(Song? song) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song?.displayTitle ?? 'Not Playing',
                  style: const TextStyle(
                    color: _silver,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ).animate(effects: [FadeEffect(duration: 300.ms, delay: 80.ms)]),
                const SizedBox(height: 4),
                Text(
                  song?.displayArtist ?? '—',
                  style: const TextStyle(
                    color: _silverDim,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ).animate(effects: [FadeEffect(duration: 300.ms, delay: 160.ms)]),
              ],
            ),
          ),
          // Heart / favourite icon
          _SilverIconBtn(
            icon: ref.watch(favoritesProvider).any((s) => s.id == song?.id)
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            size: 22,
            onTap: () {
              if (song == null) return;
              final favs = ref.read(favoritesProvider);
              final isFav = favs.any((s) => s.id == song.id);
              if (isFav) {
                ref.read(favoritesProvider.notifier).state =
                    favs.where((s) => s.id != song.id).toList();
              } else {
                ref.read(favoritesProvider.notifier).state = [...favs, song];
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(Duration position, Duration duration) {
    final progress = duration.inMilliseconds > 0
        ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: LiquidGlassContainer(
        borderRadius: 16,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
        glassOpacity: 0.1,
        child: Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: _silver,
                inactiveTrackColor: Colors.white.withValues(alpha: 0.15),
                thumbColor: Colors.white,
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayColor: Colors.white.withValues(alpha: 0.08),
                trackHeight: 3.0,
              ),
              child: Slider(
                value: progress,
                onChanged: (v) {
                  final pos = Duration(
                      milliseconds: (v * duration.inMilliseconds).toInt());
                  ref.read(audioHandlerProvider)?.seek(pos);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    position.formatted,
                    style: const TextStyle(
                      color: _silverDim,
                      fontSize: 11,
                      fontFamily: AppTheme.fontMono,
                    ),
                  ),
                  Text(
                    duration.formatted,
                    style: const TextStyle(
                      color: _silverDim,
                      fontSize: 11,
                      fontFamily: AppTheme.fontMono,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainControls(PlaybackStateEntity? state) {
    final isPlaying = state?.isPlaying ?? false;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Previous
          LiquidGlassButton(
            onPressed: () => ref.read(audioHandlerProvider)?.skipToPrevious(),
            borderRadius: 40,
            padding: const EdgeInsets.all(14),
            child: const Icon(
              Icons.skip_previous_rounded,
              color: _silver,
              size: 28,
            ),
          ),

          // Play / Pause — large glass circle
          GestureDetector(
            onTap: () {
              final handler = ref.read(audioHandlerProvider);
              isPlaying ? handler?.pause() : handler?.play();
            },
            child: AnimatedContainer(
              duration: AppConstants.shortDuration,
              width: 76,
              height: 76,
              child: LiquidGlassContainer(
                borderRadius: 38,
                glassOpacity: 0.22,
                borderOpacity: 0.35,
                shadows: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.15),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
                child: Center(
                  child: AnimatedSwitcher(
                    duration: AppConstants.shortDuration,
                    child: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      key: ValueKey(isPlaying),
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ),
              ),
            ),
          ).animate(effects: [
            ScaleEffect(
              begin: const Offset(0.85, 0.85),
              end: const Offset(1, 1),
              duration: 450.ms,
              curve: Curves.elasticOut,
            ),
          ]),

          // Next
          LiquidGlassButton(
            onPressed: () => ref.read(audioHandlerProvider)?.skipToNext(),
            borderRadius: 40,
            padding: const EdgeInsets.all(14),
            child: const Icon(
              Icons.skip_next_rounded,
              color: _silver,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecondaryControls(PlaybackStateEntity? state) {
    final isShuffled = state?.isShuffled ?? false;
    final repeatMode = state?.repeatMode ?? 0;
    final sleepTimer = ref.watch(sleepTimerProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: LiquidGlassContainer(
        borderRadius: 20,
        glassOpacity: 0.08,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Shuffle
            IconButton(
              icon: Icon(
                isShuffled
                    ? Icons.shuffle_on_rounded
                    : Icons.shuffle_rounded,
                color: isShuffled ? Colors.white : _silverDim,
                size: 22,
              ),
              onPressed: () => ref.read(audioHandlerProvider)?.setShuffleMode(
                isShuffled
                    ? AudioServiceShuffleMode.none
                    : AudioServiceShuffleMode.all,
              ),
            ),
            // Queue
            IconButton(
              icon: const Icon(Icons.queue_music_rounded,
                  color: _silverDim, size: 22),
              onPressed: _showQueueSheet,
            ),
            // Lyrics
            IconButton(
              icon: const Icon(Icons.lyrics_rounded,
                  color: _silverDim, size: 22),
              onPressed: _showLyricsSheet,
            ),
            // Sleep Timer
            GestureDetector(
              onTap: () => _showSleepTimerDialog(sleepTimer),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      sleepTimer.isActive
                          ? Icons.bedtime_rounded
                          : Icons.bedtime_outlined,
                      color: sleepTimer.isActive ? Colors.white : _silverDim,
                      size: 22,
                    ),
                    if (sleepTimer.isActive)
                      Positioned(
                        bottom: -2,
                        right: -8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _formatRemaining(sleepTimer.remaining),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Repeat
            IconButton(
              icon: Icon(
                _repeatIcon(repeatMode),
                color: repeatMode > 0 ? Colors.white : _silverDim,
                size: 22,
              ),
              onPressed: () => _cycleRepeat(repeatMode),
            ),
          ],
        ),
      ),
    );
  }

  String _formatRemaining(Duration? d) {
    if (d == null) return '';
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _showSleepTimerDialog(SleepTimerState timerState) {
    final options = const [15, 30, 45, 60];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black87,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Sleep Timer',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (timerState.isActive) ...[
              Text(
                'Pausing in ${_formatRemaining(timerState.remaining)}',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref.read(sleepTimerProvider.notifier).cancel();
                    Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent),
                  label: const Text('Cancel Timer',
                      style: TextStyle(color: Colors.redAccent)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ] else ...
              options.map(
                (min) => SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      ref
                          .read(sleepTimerProvider.notifier)
                          .start(Duration(minutes: min));
                      Navigator.pop(ctx);
                    },
                    child: Text('$min minutes',
                        style: const TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _repeatIcon(int mode) => switch (mode) {
        1 => Icons.repeat_on_rounded,
        2 => Icons.repeat_one_on_rounded,
        _ => Icons.repeat_rounded,
      };

  void _cycleRepeat(int current) {
    final next = (current + 1) % 3;
    ref.read(audioHandlerProvider)
        ?.setRepeatMode(AudioServiceRepeatMode.values[next]);
  }

  void _showQueueSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const QueueScreen(),
    );
  }

  void _showLyricsSheet() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LyricsScreen(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }
}

/// Soft colour blob for background decoration
class _Blob extends StatelessWidget {
  final Color color;
  final double size;
  const _Blob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: size / 2, sigmaY: size / 2),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// Small silver icon button
class _SilverIconBtn extends StatelessWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;
  const _SilverIconBtn(
      {required this.icon, required this.size, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Icon(icon, color: _silverDim, size: size),
      ),
    );
  }
}
