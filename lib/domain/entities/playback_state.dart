class PlaybackStateEntity {
  final bool isPlaying;
  final bool isBuffering;
  final bool isLoading;
  final Duration position;
  final Duration bufferedPosition;
  final double speed;
  final int repeatMode;
  final bool isShuffled;

  const PlaybackStateEntity({
    this.isPlaying = false,
    this.isBuffering = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.bufferedPosition = Duration.zero,
    this.speed = 1.0,
    this.repeatMode = 0,
    this.isShuffled = false,
  });
}
