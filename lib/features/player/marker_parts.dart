import 'dart:math';

import '../../data/models/scene_details.dart';

/// How long a marker without an end time plays in a reel.
const kReelMomentSeconds = 20.0;

/// One stretch of a marker reel.
class ReelPart {
  const ReelPart({required this.marker, required this.start, required this.end});

  final SceneMarker marker;
  final double start;
  final double end;

  bool contains(double position, {double slack = 0}) => position >= start - slack && position < end;
}

/// The start of the next marker after [seconds], if any.
double? _nextStart(List<SceneMarker> markers, double seconds) {
  double? next;
  for (final m in markers) {
    if (m.seconds > seconds && (next == null || m.seconds < next)) next = m.seconds;
  }
  return next;
}

/// The marked parts of a scene in order: a ranged marker to its end, a
/// moment for [kReelMomentSeconds] but not past the next marker; none past
/// [duration] (0 = unknown). Where ranges overlap, the later part begins
/// where the earlier one ended, so nothing plays twice.
List<ReelPart> reelParts(List<SceneMarker> markers, {double duration = 0}) {
  final sorted = [...markers]..sort((a, b) => a.seconds.compareTo(b.seconds));
  final parts = <ReelPart>[];
  var covered = 0.0;
  for (final m in sorted) {
    var end = m.endSeconds ?? min(m.seconds + kReelMomentSeconds, _nextStart(sorted, m.seconds) ?? double.infinity);
    if (duration > 0) end = min(end, duration);
    final start = max(m.seconds, covered);
    // Less than a second is no part worth jumping to.
    if (end - start < 1) continue;
    parts.add(ReelPart(marker: m, start: start, end: end));
    covered = end;
  }
  return parts;
}

/// A stretch the Skip button jumps over.
class SkipSegment {
  const SkipSegment({required this.id, required this.start, required this.end});

  /// The first marker's id.
  final String id;
  final double start;
  final double end;

  /// Within the segment, not counting its last second: a skip that short
  /// isn't worth a button.
  bool contains(double position) => position >= start && position < end - 1;
}

/// The parts of a scene marked with one of [tagIds]: to the marker's end, or
/// without one to the next marker; a marker with neither marks no stretch.
/// Overlapping and adjoining ones are one segment.
List<SkipSegment> skipSegments(List<SceneMarker> markers, Set<String> tagIds, {double duration = 0}) {
  if (tagIds.isEmpty) return const [];
  final segments = <SkipSegment>[];
  final sorted = [...markers]..sort((a, b) => a.seconds.compareTo(b.seconds));
  for (final m in sorted) {
    if (!m.hasAnyTag(tagIds)) continue;
    var end = m.endSeconds ?? _nextStart(sorted, m.seconds);
    if (end == null) continue;
    if (duration > 0) end = min(end, duration);
    final last = segments.lastOrNull;
    if (last != null && m.seconds <= last.end) {
      segments.last = SkipSegment(id: last.id, start: last.start, end: max(last.end, end));
    } else {
      segments.add(SkipSegment(id: m.id, start: m.seconds, end: end));
    }
  }
  return segments;
}
