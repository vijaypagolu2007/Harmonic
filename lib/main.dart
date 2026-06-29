import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';
import 'package:kimi_music_player/domain/providers/audio_provider.dart';
import 'package:kimi_music_player/domain/providers/theme_provider.dart';
import 'package:kimi_music_player/presentation/widgets/app_shell.dart';
import 'package:kimi_music_player/data/services/audio_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize AudioService
  final audioHandler = await AudioService.init(
    builder: () => LiquidGlassAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.example.kimi_music_player.channel.audio',
      androidNotificationChannelName: 'Liquid Glass Playback',
      androidNotificationOngoing: true,
      androidShowNotificationBadge: true,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        audioHandlerProvider.overrideWithValue(audioHandler),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adaptiveTheme = ref.watch(adaptiveThemeProvider);

    return MaterialApp(
      title: 'Harmoni',
      theme: adaptiveTheme,
      debugShowCheckedModeBanner: false,
      home: const AppShell(),
    );
  }
}
