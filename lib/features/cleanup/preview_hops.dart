/// The clean-up preview's way through a scene: a few seconds at every 10 %
/// (10, 20 … 90 %), so one gets a rough overview. Knows nothing of the
/// player: it is told the positions and answers where to seek.
///
/// mpv keeps reporting the old position for a while after a seek, so
/// positions count only once one lands near the target.
class PreviewHops {
  PreviewHops(this.duration, {this.hop = kPreviewHop});

  static const count = 9;

  /// Where the stops are, as fractions of the scene.
  static const fractions = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9];

  /// How far before its target a seek may land (keyframes).
  static const _early = Duration(seconds: 5);

  /// The scene's length; zero while unknown.
  Duration duration;

  /// How long each stop plays.
  final Duration hop;

  /// The stop shown (0 is 10 %), null before the first.
  int? current;

  /// Where the current stretch began.
  Duration _from = Duration.zero;

  /// The seek not yet seen in the positions.
  Duration? _target;

  /// Whether it jumps at all: a scene whose stops are no further apart than
  /// a hop plays straight through.
  bool get hopping => duration * 0.1 > hop;

  Duration stop(int index) => duration * (index + 1) ~/ 10;

  /// Where to begin; null for the scene's start.
  Duration? start() {
    current = null;
    _from = Duration.zero;
    _target = null;
    if (!hopping) return null;
    jump(stop(0));
    return _from;
  }

  /// A seek to [target] is under way (a tap or scrub on the timeline): it
  /// plays for a hop, then the next stop follows. Returns where to seek:
  /// not so close to the end that the player loops before a position near
  /// the target arrives, which would end the hopping.
  Duration jump(Duration target) {
    if (duration > Duration.zero) {
      final latest = duration - (hopping ? hop : duration * 0.1);
      if (target > latest) target = latest;
    }
    current = _stopAt(target);
    _from = target;
    _target = target;
    return target;
  }

  /// The player is at [position]: where to seek now, or null to play on.
  Duration? onPosition(Duration position) {
    if (_target case final target?) {
      if (position < target - _early || position >= target + hop) return null;
      _target = null;
    }
    if (!hopping) {
      current = _stopAt(position);
      return null;
    }
    // The end came round to the start (the player loops).
    final wrapped = position < _from - _early;
    if (!wrapped && position - _from < hop) return null;
    var next = 0;
    if (!wrapped) {
      while (next < count && stop(next) <= position) {
        next++;
      }
    }
    final target = stop(next % count);
    jump(target);
    return target;
  }

  /// The last stop at or before [position].
  int? _stopAt(Duration position) {
    if (duration <= Duration.zero) return null;
    int? at;
    for (var i = 0; i < count && stop(i) <= position; i++) {
      at = i;
    }
    return at;
  }
}

const kPreviewHop = Duration(seconds: 3);
