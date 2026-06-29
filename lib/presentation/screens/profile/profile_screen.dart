import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import '../../../domain/providers/theme_provider.dart';
import '../../../domain/providers/music_provider.dart';
import '../../../domain/providers/playlist_provider.dart';
import '../../../domain/providers/user_profile_provider.dart';
import '../../../domain/providers/sleep_timer_provider.dart';
import '../../../domain/providers/audio_provider.dart';
import '../../widgets/liquid_glass/liquid_glass_container.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dynamicTheme = ref.watch(dynamicThemeProvider);
    final songs = ref.watch(allSongsProvider);
    final playlistsAsync = ref.watch(playlistNotifierProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final profile = profileAsync.value;
    final sleepTimer = ref.watch(sleepTimerProvider);
    final recentlyPlayed = ref.watch(recentlyPlayedProvider);

    final totalSongs = songs.value?.length ?? 0;
    final playlistCount = playlistsAsync.value?.length ?? 0;
    final recentCount = recentlyPlayed.value?.length ?? 0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  dynamicTheme.accent.withValues(alpha: 0.35),
                  dynamicTheme.background,
                  Colors.black,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // ── Header ─────────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_rounded,
                              color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          'Profile',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Avatar + Name card ─────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: _ProfileCard(profile: profile, theme: dynamicTheme),
                  ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
                ),

                // ── Stats ──────────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: 'Songs',
                            value: '$totalSongs',
                            icon: Icons.library_music_rounded,
                            theme: dynamicTheme,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            label: 'Playlists',
                            value: '$playlistCount',
                            icon: Icons.queue_music_rounded,
                            theme: dynamicTheme,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            label: 'Played',
                            value: '$recentCount',
                            icon: Icons.history_rounded,
                            theme: dynamicTheme,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 80.ms, duration: 500.ms).slideY(begin: 0.1),
                ),

                // ── Settings section ───────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    child: const Text(
                      'Settings',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: LiquidGlassContainer(
                      borderRadius: 24,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      glassOpacity: 0.08,
                      child: Column(
                        children: [
                          // Dynamic Theme toggle
                          _ToggleTile(
                            icon: Icons.palette_rounded,
                            iconColor: const Color(0xFFB388FF),
                            title: 'Dynamic Theme',
                            subtitle: 'Colours adapt to album art',
                            value: profile?.dynamicThemeEnabled ?? true,
                            onChanged: (_) => ref
                                .read(userProfileProvider.notifier)
                                .toggleDynamicTheme(),
                          ),
                          _divider(),

                          // Sleep Timer tile
                          _SleepTimerTile(
                              sleepTimer: sleepTimer, ref: ref),
                          _divider(),

                          // Clear History
                          _ActionTile(
                            icon: Icons.history_rounded,
                            iconColor: const Color(0xFF80CBC4),
                            title: 'Clear History',
                            subtitle: 'Remove recently played list',
                            onTap: () => _confirmClearHistory(context, ref),
                          ),
                          _divider(),

                          // About
                          _InfoTile(
                            icon: Icons.info_outline_rounded,
                            iconColor: const Color(0xFF90CAF9),
                            title: 'About Harmoni',
                            trailing: 'v1.0.0',
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: 160.ms, duration: 500.ms).slideY(begin: 0.1),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() =>
      const Divider(color: Colors.white10, height: 1, indent: 56, endIndent: 16);

  void _confirmClearHistory(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black87,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear History',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('This will remove all recently played tracks.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              // Clear recently played
              ref.read(recentlyPlayedProvider.notifier).clear();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('History cleared'),
                  backgroundColor: Colors.black87,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Clear',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}

// ── Profile card (avatar + name + edit) ─────────────────────────────────────
class _ProfileCard extends ConsumerStatefulWidget {
  final UserProfile? profile;
  final DynamicTheme theme;
  const _ProfileCard({required this.profile, required this.theme});

  @override
  ConsumerState<_ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends ConsumerState<_ProfileCard> {
  File? _avatarFile;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() => _avatarFile = File(picked.path));
    }
  }

  void _showEditName() async {
    final controller =
        TextEditingController(text: widget.profile?.name ?? '');
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black87,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Name',
            style:
                TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Your name',
            hintStyle:
                TextStyle(color: Colors.white.withValues(alpha: 0.4)),
            enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white38)),
            focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white)),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                ref.read(userProfileProvider.notifier).updateName(name);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    return LiquidGlassContainer(
      borderRadius: 24,
      padding: const EdgeInsets.all(24),
      glassOpacity: 0.15,
      child: Row(
        children: [
          // Avatar with pick-photo overlay
          GestureDetector(
            onTap: _pickImage,
            child: Stack(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.theme.accent.withValues(alpha: 0.4),
                    border: Border.all(color: Colors.white38, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: widget.theme.accent.withValues(alpha: 0.35),
                        blurRadius: 24,
                        spreadRadius: 2,
                      ),
                    ],
                    image: _avatarFile != null
                        ? DecorationImage(
                            image: FileImage(_avatarFile!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _avatarFile == null
                      ? const Icon(Icons.person_rounded,
                          size: 42, color: Colors.white)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.2),
                      border: Border.all(color: Colors.white38),
                    ),
                    child: const Icon(Icons.camera_alt_rounded,
                        size: 14, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: _showEditName,
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          profile?.name ?? 'Music Lover',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.edit_rounded,
                          color: Colors.white54, size: 16),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                  child: Text(
                    'Harmoni Listener',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.75),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stat card ────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final DynamicTheme theme;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.theme});

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      glassOpacity: 0.1,
      child: Column(
        children: [
          Icon(icon, color: Colors.white54, size: 24),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const SizedBox(height: 4),
          Text(label,
              style:
                  const TextStyle(fontSize: 11, color: Colors.white54)),
        ],
      ),
    );
  }
}

// ── Toggle tile ───────────────────────────────────────────────────────────────
class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleTile(
      {required this.icon,
      required this.iconColor,
      required this.title,
      required this.subtitle,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: iconColor.withValues(alpha: 0.2),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: const TextStyle(color: Colors.white54, fontSize: 12)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: Colors.white38,
        activeColor: Colors.white,
        inactiveTrackColor: Colors.white12,
      ),
    );
  }
}

// ── Sleep timer settings tile ─────────────────────────────────────────────────
class _SleepTimerTile extends StatelessWidget {
  final SleepTimerState sleepTimer;
  final WidgetRef ref;
  const _SleepTimerTile({required this.sleepTimer, required this.ref});

  String _fmt(Duration? d) {
    if (d == null) return '';
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _showDialog(BuildContext context) {
    const options = [15, 30, 45, 60];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black87,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.bedtime_rounded, color: Colors.white70),
            const SizedBox(width: 10),
            const Text('Sleep Timer',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (sleepTimer.isActive) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.timer_rounded,
                        color: Colors.white70, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Pausing in ${_fmt(sleepTimer.remaining)}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref.read(sleepTimerProvider.notifier).cancel();
                    Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.cancel_rounded,
                      color: Colors.redAccent),
                  label: const Text('Cancel Timer',
                      style: TextStyle(color: Colors.redAccent)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ] else
              ...options.map(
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
                        style: const TextStyle(
                            color: Colors.white, fontSize: 16)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => _showDialog(context),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: const Color(0xFFFFCC80).withValues(alpha: 0.2),
        ),
        child: const Icon(Icons.bedtime_rounded,
            color: Color(0xFFFFCC80), size: 20),
      ),
      title: const Text('Sleep Timer',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w600)),
      subtitle: Text(
        sleepTimer.isActive
            ? 'Active — pausing in ${_fmt(sleepTimer.remaining)}'
            : 'Tap to set a timer',
        style: TextStyle(
          color: sleepTimer.isActive
              ? const Color(0xFFFFCC80)
              : Colors.white54,
          fontSize: 12,
          fontWeight: sleepTimer.isActive ? FontWeight.w600 : null,
        ),
      ),
      trailing: sleepTimer.isActive
          ? Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFFFFCC80).withValues(alpha: 0.2),
              ),
              child: Text(
                _fmt(sleepTimer.remaining),
                style: const TextStyle(
                  color: Color(0xFFFFCC80),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : const Icon(Icons.chevron_right_rounded,
              color: Colors.white38),
    );
  }
}

// ── Action tile (tap only) ────────────────────────────────────────────────────
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ActionTile(
      {required this.icon,
      required this.iconColor,
      required this.title,
      required this.subtitle,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: iconColor.withValues(alpha: 0.2),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: const TextStyle(color: Colors.white54, fontSize: 12)),
      trailing:
          const Icon(Icons.chevron_right_rounded, color: Colors.white38),
    );
  }
}

// ── Info tile (display only) ──────────────────────────────────────────────────
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String trailing;
  const _InfoTile(
      {required this.icon,
      required this.iconColor,
      required this.title,
      required this.trailing});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: iconColor.withValues(alpha: 0.2),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w600)),
      trailing: Text(trailing,
          style: const TextStyle(color: Colors.white54, fontSize: 13)),
    );
  }
}
