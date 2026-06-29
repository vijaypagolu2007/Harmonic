import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/providers/audio_provider.dart';
import '../../domain/providers/music_provider.dart';
import '../../domain/providers/theme_provider.dart';
import '../../domain/entities/song.dart';
import '../screens/home/home_screen.dart';
import '../screens/library/library_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/queue/queue_screen.dart';
import 'player/mini_player.dart';

/// Controls which bottom-nav tab is active
final activeTabProvider = StateProvider<int>((ref) => 0);

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const List<_NavItem> _navItems = [
    _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.library_music_outlined, activeIcon: Icons.library_music_rounded, label: 'Library'),
    _NavItem(icon: Icons.search_outlined, activeIcon: Icons.search_rounded, label: 'Search'),
    _NavItem(icon: Icons.queue_music_outlined, activeIcon: Icons.queue_music_rounded, label: 'Queue'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(activeTabProvider);
    final currentSong = ref.watch(currentSongProvider);
    final dynamicTheme = ref.watch(dynamicThemeProvider);
    final hasSong = currentSong.value != null;

    // Track recently played history
    ref.listen<AsyncValue<Song?>>(currentSongProvider, (previous, next) {
      if (next.hasValue && next.value != null) {
        // Only track if song actually changed
        if (previous?.value?.id != next.value!.id) {
          ref.read(recentlyPlayedProvider.notifier).addSong(next.value!);
        }
      }
    });

    return Scaffold(
      // Transparent so the gradient background layer shows through glass
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ── Layer 1: Full-screen gradient background (non-interactive) ─
          IgnorePointer(child: _GradientBackground(theme: dynamicTheme)),

          // ── Layer 2: Page content ─────────────────────────────────────
          AnimatedSwitcher(
            duration: AppConstants.mediumDuration,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: child,
            ),
            child: KeyedSubtree(
              key: ValueKey(activeTab),
              child: _pages(activeTab),
            ),
          ),

          // ── Layer 3: Mini Player (floats above nav, respects safe area) ─
          if (hasSong)
            Positioned(
              left: 0,
              right: 0,
              bottom: _GlassNavBar.height +
                  MediaQuery.of(context).padding.bottom,
              child: const MiniPlayer(),
            ),

          // ── Layer 4: Glass Navigation Bar ────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _GlassNavBar(
              items: _navItems,
              activeIndex: activeTab,
              onTap: (i) => ref.read(activeTabProvider.notifier).state = i,
              theme: dynamicTheme,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pages(int index) {
    return switch (index) {
      0 => const HomeScreen(),
      1 => const LibraryScreen(),
      2 => const SearchScreen(),
      3 => const QueueScreen(fullPage: true),
      _ => const HomeScreen(),
    };
  }
}

/// ── Animated gradient background ─────────────────────────────────────────
class _GradientBackground extends StatefulWidget {
  final DynamicTheme theme;
  const _GradientBackground({required this.theme});

  @override
  State<_GradientBackground> createState() => _GradientBackgroundState();
}

class _GradientBackgroundState extends State<_GradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.lerp(
                Alignment.topLeft,
                Alignment.topCenter,
                t,
              )!,
              end: Alignment.lerp(
                Alignment.bottomRight,
                Alignment.bottomLeft,
                t,
              )!,
              colors: [
                widget.theme.background,
                Color.lerp(
                  widget.theme.background,
                  widget.theme.accent.withValues(alpha: 0.25),
                  t,
                )!,
                Color.lerp(
                  widget.theme.vibrant.withValues(alpha: 0.2),
                  widget.theme.muted.withValues(alpha: 0.3),
                  t,
                )!,
                widget.theme.background,
              ],
              stops: const [0.0, 0.35, 0.65, 1.0],
            ),
          ),
        );
      },
    );
  }
}

// ── Nav item data ──────────────────────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}

// ── Glass navigation bar ───────────────────────────────────────────────────
class _GlassNavBar extends StatelessWidget {
  static const double height = 72.0;

  final List<_NavItem> items;
  final int activeIndex;
  final ValueChanged<int> onTap;
  final DynamicTheme theme;

  const _GlassNavBar({
    required this.items,
    required this.activeIndex,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          height: height + bottomPadding,
          padding: EdgeInsets.only(bottom: bottomPadding),
          decoration: BoxDecoration(
            // White-tinted glass panel
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.18),
                width: 0.6,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              items.length,
              (i) => _NavTile(
                item: items[i],
                isActive: i == activeIndex,
                onTap: () => onTap(i),
                // Silver active color instead of orange
                accentColor: const Color(0xFFE8E8EC),
                inactiveColor: Colors.white.withValues(alpha: 0.38),
              ),
            ),
          ),
        ),
      ),
    ).animate(
      effects: [
        SlideEffect(
          begin: const Offset(0, 1),
          end: Offset.zero,
          duration: 600.ms,
          curve: Curves.easeOutCubic,
        ),
        FadeEffect(duration: 500.ms),
      ],
    );
  }
}

// ── Individual nav tile ────────────────────────────────────────────────────
class _NavTile extends StatefulWidget {
  final _NavItem item;
  final bool isActive;
  final VoidCallback onTap;
  final Color accentColor;
  final Color inactiveColor;

  const _NavTile({
    required this.item,
    required this.isActive,
    required this.onTap,
    required this.accentColor,
    required this.inactiveColor,
  });

  @override
  State<_NavTile> createState() => _NavTileState();
}

class _NavTileState extends State<_NavTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.82), weight: 40),
      TweenSequenceItem(
          tween: Tween(begin: 0.82, end: 1.0)
              .chain(CurveTween(curve: Curves.elasticOut)),
          weight: 60),
    ]).animate(_bounceCtrl);
  }

  @override
  void didUpdateWidget(_NavTile old) {
    super.didUpdateWidget(old);
    if (widget.isActive && !old.isActive) _bounceCtrl.forward(from: 0);
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Active glow pill
            AnimatedContainer(
              duration: AppConstants.shortDuration,
              height: 3,
              width: widget.isActive ? 28 : 0,
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                color: widget.accentColor,
                borderRadius: BorderRadius.circular(2),
                boxShadow: widget.isActive
                    ? [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.55),
                          blurRadius: 6,
                          spreadRadius: 0,
                        )
                      ]
                    : null,
              ),
            ),
            ScaleTransition(
              scale: _scaleAnim,
              child: AnimatedSwitcher(
                duration: AppConstants.shortDuration,
                child: Icon(
                  widget.isActive ? widget.item.activeIcon : widget.item.icon,
                  key: ValueKey(widget.isActive),
                  color: widget.isActive
                      ? widget.accentColor
                      : widget.inactiveColor,
                  size: 26,
                ),
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: AppConstants.shortDuration,
              style: TextStyle(
                fontSize: 10,
                fontWeight: widget.isActive ? FontWeight.w700 : FontWeight.w400,
                color: widget.isActive
                    ? widget.accentColor
                    : widget.inactiveColor,
                letterSpacing: widget.isActive ? 0.5 : 0,
              ),
              child: Text(widget.item.label),
            ),
          ],
        ),
      ),
    );
  }
}
