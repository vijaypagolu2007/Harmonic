import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  final String name;
  final bool isPremium;
  final bool dynamicThemeEnabled;
  final bool equalizerEnabled;

  UserProfile({
    required this.name,
    this.isPremium = false,
    this.dynamicThemeEnabled = true,
    this.equalizerEnabled = false,
  });

  UserProfile copyWith({
    String? name,
    bool? isPremium,
    bool? dynamicThemeEnabled,
    bool? equalizerEnabled,
  }) {
    return UserProfile(
      name: name ?? this.name,
      isPremium: isPremium ?? this.isPremium,
      dynamicThemeEnabled: dynamicThemeEnabled ?? this.dynamicThemeEnabled,
      equalizerEnabled: equalizerEnabled ?? this.equalizerEnabled,
    );
  }
}

class UserProfileNotifier extends StateNotifier<AsyncValue<UserProfile>> {
  UserProfileNotifier() : super(const AsyncValue.loading()) {
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString('user_name') ?? 'Music Lover';
      final isPremium = prefs.getBool('user_premium') ?? false;
      final dynamicThemeEnabled = prefs.getBool('setting_dynamic_theme') ?? true;
      final equalizerEnabled = prefs.getBool('setting_equalizer') ?? false;

      state = AsyncValue.data(UserProfile(
        name: name,
        isPremium: isPremium,
        dynamicThemeEnabled: dynamicThemeEnabled,
        equalizerEnabled: equalizerEnabled,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    state.whenData((profile) {
      state = AsyncValue.data(profile.copyWith(name: name));
    });
  }

  Future<void> toggleDynamicTheme() async {
    state.whenData((profile) async {
      final newValue = !profile.dynamicThemeEnabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('setting_dynamic_theme', newValue);
      state = AsyncValue.data(profile.copyWith(dynamicThemeEnabled: newValue));
    });
  }

  Future<void> toggleEqualizer() async {
    state.whenData((profile) async {
      final newValue = !profile.equalizerEnabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('setting_equalizer', newValue);
      state = AsyncValue.data(profile.copyWith(equalizerEnabled: newValue));
    });
  }
}

final userProfileProvider = StateNotifierProvider<UserProfileNotifier, AsyncValue<UserProfile>>((ref) {
  return UserProfileNotifier();
});
