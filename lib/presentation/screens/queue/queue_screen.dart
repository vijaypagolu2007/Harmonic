import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:just_audio/just_audio.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/color_extensions.dart';
import '../../../domain/entities/song.dart';
import '../../../domain/providers/audio_provider.dart';
import '../../../domain/providers/theme_provider.dart';
import '../../widgets/liquid_glass/liquid_glass_container.dart';

class QueueScreen extends ConsumerWidget {
  /// When true, renders as a full-page tab (with Scaffold + SafeArea).
  /// When false (default), renders as a bottom-sheet modal panel.
  final bool fullPage;

  const QueueScreen({super.key, this.fullPage = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(queueProvider);
    final currentIndex = ref.watch(currentIndexProvider);
    final dynamicTheme = ref.watch(dynamicThemeProvider);
    final player = ref.read(audioPlayerProvider);

    if (fullPage) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: _QueueContent(
            queue: queue,
            currentIndex: currentIndex,
            dynamicTheme: dynamicTheme,
            fullPage: true,
          ),
        ),
      );
    }

    // Modal bottom sheet mode
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppConstants.cornerRadiusLarge),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          decoration: BoxDecoration(
            color: dynamicTheme.background.withValues(alpha: 0.95),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppConstants.cornerRadiusLarge),
            ),
          ),
          child: _QueueContent(
            queue: queue,
            currentIndex: currentIndex,
            dynamicTheme: dynamicTheme,
            fullPage: false,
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
      ],
    );
  }
}

class _QueueContent extends ConsumerWidget {
  final AsyncValue<List<Song>> queue;
  final AsyncValue<int?> currentIndex;
  final DynamicTheme dynamicTheme;
  final bool fullPage;

  const _QueueContent({
    required this.queue,
    required this.currentIndex,
    required this.dynamicTheme,
    required this.fullPage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songCount = queue.value?.length ?? 0;

    return Column(
      mainAxisSize: fullPage ? MainAxisSize.max : MainAxisSize.min,
      children: [
        // Drag handle (only for modal)
        if (!fullPage)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 36,
            height: 5,
            decoration: BoxDecoration(
              color: dynamicTheme.textSecondary.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(3),
            ),
          ),

        // Header
        Padding(
          padding: EdgeInsets.fromLTRB(24, fullPage ? 20 : 8, 24, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Up Next',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: dynamicTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: fullPage ? 28 : 20,
                    ),
              ),
              Text(
                '$songCount songs',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: dynamicTheme.textSecondary,
                    ),
              ),
            ],
          ),
        ),

        // Empty state
        if (songCount == 0)
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.queue_music_rounded,
                    size: 70,
                    color: dynamicTheme.textSecondary.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Queue is empty',
                    style: TextStyle(
                      color: dynamicTheme.textSecondary,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Play a song to get started',
                    style: TextStyle(
                      color: dynamicTheme.textTertiary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Flexible(
            child: ReorderableListView.builder(
              shrinkWrap: !fullPage,
              padding: EdgeInsets.only(
                  bottom: fullPage ? 160 : 16), // space for mini player
              itemCount: songCount,
              proxyDecorator: (child, index, animation) {
                return Material(
                  type: MaterialType.transparency,
                  child: child,
                );
              },
              onReorder: (oldIndex, newIndex) {
                // Let the handler figure out the index adjustment to keep it simple!
                // Wait, moveQueueItem already adjusts newIndex internally if we pass the original ones?
                // Actually flutter ReorderableListView passes newIndex which is shifted if dragging downwards.
                // We shouldn't adjust it twice. We will pass it exactly as is to moveQueueItem which we updated to NOT do newIndex-- if we do it here. 
                // Wait, if I do newIndex-- inside moveQueueItem, I shouldn't do it here. Or if I do it here, remove it from moveQueueItem!
                // Since moveQueueItem does `if(newIndex > oldIndex) newIndex--;` I can just pass the raw parameters!
                final handler = ref.read(audioHandlerProvider);
                handler?.moveQueueItem(oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final song = queue.value?[index];
                if (song == null) return const SizedBox.shrink(key: Key('empty'));
                final isCurrent = index == (currentIndex.value ?? -1);
                return _QueueTile(
                  key: ValueKey(song.id),
                  song: song,
                  index: index,
                  isCurrent: isCurrent,
                  theme: dynamicTheme,
                  onTap: () {
                    final handler = ref.read(audioHandlerProvider);
                    handler?.skipToQueueItem(index);
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}

class _QueueTile extends StatelessWidget {
  final Song song;
  final int index;
  final bool isCurrent;
  final DynamicTheme theme;
  final VoidCallback onTap;

  const _QueueTile({
    super.key,
    required this.song,
    required this.index,
    required this.isCurrent,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SongArtwork(
          artwork: song.artwork,
          songTitle: song.displayTitle,
          size: 48,
          borderRadius: 8,
        ),
      ),
      title: Text(
        song.displayTitle,
        style: TextStyle(
          color: isCurrent ? theme.accent : theme.textPrimary,
          fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        song.displayArtist,
        style: TextStyle(color: theme.textSecondary, fontSize: 12),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: ReorderableDragStartListener(
        index: index,
        child: Icon(Icons.drag_handle_rounded, color: theme.textTertiary),
      ),
      onTap: onTap,
      ),
    );
  }
}
