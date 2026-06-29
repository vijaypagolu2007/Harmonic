import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../domain/providers/theme_provider.dart';
import '../../../domain/providers/music_provider.dart';
import '../../../domain/providers/playlist_provider.dart';
import '../../../domain/providers/user_profile_provider.dart';
import '../../widgets/liquid_glass/liquid_glass_container.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dynamicTheme = ref.watch(dynamicThemeProvider);
    final songs = ref.watch(allSongsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent, // Assumes background gradient from app shell
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              dynamicTheme.accent.withValues(alpha: 0.3),
              Colors.black,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  children: [
                    _buildProfileCard(context, ref, dynamicTheme),
                    const SizedBox(height: 24),
                    _buildStatsRow(ref, songs.value?.length ?? 0, dynamicTheme),
                    const SizedBox(height: 32),
                    const Padding(
                      padding: EdgeInsets.only(left: 8, bottom: 12),
                      child: Text('Settings', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    _buildSettingsList(ref, dynamicTheme),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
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
    );
  }

  Widget _buildProfileCard(BuildContext context, WidgetRef ref, DynamicTheme theme) {
    final profileAsync = ref.watch(userProfileProvider);
    final profile = profileAsync.value;

    return LiquidGlassContainer(
      borderRadius: 24,
      padding: const EdgeInsets.all(24),
      glassOpacity: 0.15,
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.accent.withValues(alpha: 0.5),
              border: Border.all(color: Colors.white38, width: 2),
              boxShadow: [
                BoxShadow(color: theme.accent.withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 2),
              ],
            ),
            child: const Icon(Icons.person, size: 40, color: Colors.white),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _showEditNameDialog(context, ref, profile?.name ?? ''),
                  child: Row(
                    children: [
                      Text(
                        profile?.name ?? 'Loading...',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.edit, color: Colors.white54, size: 16),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  (profile?.isPremium ?? false) ? 'Premium Member' : 'Free Tier',
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1);
  }

  Future<void> _showEditNameDialog(BuildContext context, WidgetRef ref, String currentName) async {
    final controller = TextEditingController(text: currentName);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black87,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Name', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white54)),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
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
                ref.read(userProfileProvider.notifier).updateName(name);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(WidgetRef ref, int totalSongs, DynamicTheme theme) {
    final playlistsAsync = ref.watch(playlistNotifierProvider);
    final playlistCount = playlistsAsync.value?.length ?? 0;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard('Total Songs', '$totalSongs', Icons.library_music, theme),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard('Playlists', '$playlistCount', Icons.queue_music, theme),
        ),
      ],
    ).animate().fadeIn(delay: 100.ms, duration: 500.ms).slideY(begin: 0.1);
  }

  Widget _buildStatCard(String title, String value, IconData icon, DynamicTheme theme) {
    return LiquidGlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      glassOpacity: 0.1,
      child: Column(
        children: [
          Icon(icon, color: Colors.white54, size: 28),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.white54)),
        ],
      ),
    );
  }

  Widget _buildSettingsList(WidgetRef ref, DynamicTheme theme) {
    final profileAsync = ref.watch(userProfileProvider);
    final profile = profileAsync.value;

    return LiquidGlassContainer(
      borderRadius: 24,
      padding: const EdgeInsets.symmetric(vertical: 8),
      glassOpacity: 0.08,
      child: Column(
        children: [
          _buildSettingsTile(
            Icons.color_lens, 
            'Dynamic Theme', 
            '', 
            true, 
            profile?.dynamicThemeEnabled ?? true,
            (val) => ref.read(userProfileProvider.notifier).toggleDynamicTheme(),
          ),
          _buildDivider(),
          _buildSettingsTile(
            Icons.equalizer, 
            'Equalizer', 
            '', 
            true, 
            profile?.equalizerEnabled ?? false,
            (val) => ref.read(userProfileProvider.notifier).toggleEqualizer(),
          ),
          _buildDivider(),
          _buildSettingsTile(Icons.timer, 'Sleep Timer', 'Off', false, false, null),
          _buildDivider(),
          _buildSettingsTile(Icons.info_outline, 'About', 'v2.7.0 Liquid', false, false, null),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 500.ms).slideY(begin: 0.1);
  }

  Widget _buildSettingsTile(IconData icon, String title, String trailing, bool hasSwitch, bool switchValue, ValueChanged<bool>? onChanged) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: hasSwitch 
        ? Switch(value: switchValue, onChanged: onChanged, activeThumbColor: Colors.white, activeTrackColor: Colors.white38)
        : Text(trailing, style: const TextStyle(color: Colors.white54)),
    );
  }

  Widget _buildDivider() {
    return const Divider(color: Colors.white12, height: 1, indent: 56, endIndent: 16);
  }
}
