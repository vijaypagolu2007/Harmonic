import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'audio_provider.dart';

class SleepTimerState {
  final Duration? remaining;
  final bool isActive;

  const SleepTimerState({this.remaining, this.isActive = false});

  SleepTimerState copyWith({Duration? remaining, bool? isActive}) {
    return SleepTimerState(
      remaining: remaining ?? this.remaining,
      isActive: isActive ?? this.isActive,
    );
  }
}

class SleepTimerNotifier extends StateNotifier<SleepTimerState> {
  final Ref ref;
  Timer? _countdownTimer;

  SleepTimerNotifier(this.ref) : super(const SleepTimerState());

  void start(Duration duration) {
    _countdownTimer?.cancel();
    state = SleepTimerState(remaining: duration, isActive: true);

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = state.remaining;
      if (remaining == null || remaining.inSeconds <= 0) {
        _expire();
        return;
      }
      state = state.copyWith(remaining: remaining - const Duration(seconds: 1));
    });
  }

  void cancel() {
    _countdownTimer?.cancel();
    state = const SleepTimerState();
  }

  void _expire() {
    _countdownTimer?.cancel();
    ref.read(audioHandlerProvider)?.pause();
    state = const SleepTimerState();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }
}

final sleepTimerProvider =
    StateNotifierProvider<SleepTimerNotifier, SleepTimerState>((ref) {
  return SleepTimerNotifier(ref);
});
