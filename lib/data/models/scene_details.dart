import '../../core/api/documents/scenes.graphql.dart';
import 'json.dart';
import 'tag.dart';

/// One playable endpoint from `sceneStreams` (direct file or a transcode).
class SceneStream {
  const SceneStream({required this.url, required this.label, this.mimeType});

  final String url;

  /// As named by Stash, e.g. "Direct stream", "HLS 720p".
  final String label;
  final String? mimeType;

  factory SceneStream.fromGraphql(Query$FindSceneDetails$findScene$sceneStreams s) =>
      SceneStream(url: s.url, label: nonEmpty(s.label) ?? 'Stream', mimeType: nonEmpty(s.mime_type));

  bool get isHls => mimeType?.contains('mpegurl') ?? label.toUpperCase().startsWith('HLS');
  bool get isDirect => label.toLowerCase().startsWith('direct');

  /// The transcode's format as the label names it: "HLS", "MP4", ...
  String get format => streamFormatOf(label);

  /// The transcode's height, from Stash's `resolution` URL parameter or
  /// else the label; null for the original file or when unknown.
  int? get height {
    if (isDirect) return null;
    final resolution = Uri.tryParse(url)?.queryParameters['resolution'];
    return _resolutionHeights[resolution] ?? streamHeightOf(label);
  }

  static const _resolutionHeights = {
    'LOW': 240,
    'STANDARD': 480,
    'STANDARD_HD': 720,
    'FULL_HD': 1080,
    'FOUR_K': 2160,
  };
}

String streamFormatOf(String label) => label.trim().split(' ').first.toUpperCase();

/// "HLS Standard HD (720p)" → 720, "MP4 4k" → 2160; null without a height.
int? streamHeightOf(String label) {
  if (RegExp(r'\b4k\b', caseSensitive: false).hasMatch(label)) return 2160;
  final match = RegExp(r'(\d{3,4})p\b').firstMatch(label);
  return match == null ? null : int.parse(match.group(1)!);
}

/// The stream to play for the preferred stream label (the player's HD button or the
/// settings): that exact stream, else the same format at the preferred
/// height, else the next lower one. Null means the original file: also when
/// every transcode is smaller than preferred, as the original is then no
/// larger than wanted.
SceneStream? pickPreferredStream(List<SceneStream> streams, String preferred) {
  final exact = streams.where((s) => s.label == preferred).firstOrNull;
  if (exact != null) return exact;
  final want = streamHeightOf(preferred);
  if (want == null) return null;
  final format = streamFormatOf(preferred);
  final candidates = [
    for (final s in streams)
      if (!s.isDirect && s.format == format && s.height != null) s,
  ]..sort((a, b) => b.height!.compareTo(a.height!));
  if (candidates.isEmpty || candidates.first.height! < want) return null;
  return candidates.where((s) => s.height! <= want).firstOrNull;
}

/// A scene marker, shown as a chapter. Newer Stash versions let a marker
/// span a range ([endSeconds]); older ones only mark a moment.
class SceneMarker {
  const SceneMarker({
    required this.id,
    required this.title,
    required this.seconds,
    this.endSeconds,
    this.screenshotUrl,
    this.tag,
    this.ownTitle = '',
    this.otherTagIds = const [],
  });

  final String id;

  /// The marker's title, or its primary tag's name when it has none.
  final String title;

  /// The title as set on the marker, empty when it has none (for editing).
  final String ownTitle;

  /// The primary tag; null in older test data.
  final Tag? tag;

  /// The marker's further tags, beside [tag].
  final List<String> otherTagIds;
  final double seconds;

  /// The end of a ranged marker; null for a marked moment. Only set when
  /// after [seconds] (see [markerEnd]).
  final double? endSeconds;

  /// Stash's still of the marker (generated with the marker previews); the
  /// URL is set even when the file is missing, then it fails to load.
  final String? screenshotUrl;

  bool get isRange => endSeconds != null;

  /// Whether the primary or a further tag is one of [ids].
  bool hasAnyTag(Set<String> ids) => ids.contains(tag?.id) || otherTagIds.any(ids.contains);

  /// Length of a ranged marker in seconds; null for a moment.
  double? get rangeSeconds => endSeconds == null ? null : endSeconds! - seconds;

  /// Whether [position] lies inside this ranged marker.
  bool containsInRange(double position) =>
      endSeconds != null && position >= seconds && position < endSeconds!;

  SceneMarker withEnd(double? end) => SceneMarker(
        id: id,
        title: title,
        seconds: seconds,
        endSeconds: markerEnd(seconds, end),
        screenshotUrl: screenshotUrl,
        tag: tag,
        ownTitle: ownTitle,
        otherTagIds: otherTagIds,
      );

  factory SceneMarker.fromFields(Fragment$MarkerFields m) => SceneMarker(
        id: m.id,
        title: nonEmpty(m.title) ?? nonEmpty(m.primary_tag.name) ?? 'Marker',
        ownTitle: m.title,
        tag: Tag.fromRef(m.primary_tag),
        otherTagIds: [for (final t in m.tags) t.id],
        seconds: m.seconds,
        screenshotUrl: nonEmpty(m.screenshot),
      );
}

/// A marker's end as the app uses it: null unless after the start (Stash
/// allows an end equal to the start, which marks no range).
double? markerEnd(double start, double? end) => end != null && end > start ? end : null;

/// A video file of a scene, as Stash's scan reports it.
class SceneFile {
  const SceneFile({
    required this.path,
    this.size,
    this.format,
    this.width,
    this.height,
    this.duration,
    this.videoCodec,
    this.audioCodec,
    this.frameRate,
    this.bitRate,
    this.modified,
  });

  final String path;

  /// Bytes.
  final double? size;

  /// Container, e.g. "mp4".
  final String? format;
  final int? width;
  final int? height;

  /// Seconds.
  final double? duration;
  final String? videoCodec;
  final String? audioCodec;
  final double? frameRate;

  /// Bits per second.
  final int? bitRate;
  final DateTime? modified;

  /// Unknown values (Stash reports 0 or "") become null.
  factory SceneFile.fromGraphql(Fragment$SceneFileFields f) {
    T? positive<T extends num>(T v) => v > 0 ? v : null;
    return SceneFile(
      path: f.path,
      size: positive(f.size)?.toDouble(),
      format: nonEmpty(f.format)?.trim(),
      width: positive(f.width),
      height: positive(f.height),
      duration: positive(f.duration),
      videoCodec: nonEmpty(f.video_codec)?.trim(),
      audioCodec: nonEmpty(f.audio_codec)?.trim(),
      frameRate: positive(f.frame_rate),
      bitRate: positive(f.bit_rate),
      modified: parseDate(f.mod_time),
    );
  }

  /// File name without the folders (Stash paths may use either separator).
  String get name => path.split(RegExp(r'[/\\]')).last;
}

/// A subtitle file Stash has for a scene (`captions`), served by
/// `paths.caption?lang=…&type=…` as WebVTT.
class SceneCaption {
  const SceneCaption({required this.languageCode, required this.type, required this.url});

  /// ISO 639 code as Stash stores it; "00" (or empty) = language unknown.
  final String languageCode;

  /// The file's format ("srt", "vtt").
  final String type;
  final String url;

  bool get languageKnown => languageCode.isNotEmpty && languageCode != '00';

  /// Identifies the caption within its scene.
  String get id => '$languageCode:$type';

  static SceneCaption? build(String? base, String languageCode, String type) {
    final root = nonEmpty(base);
    final uri = root == null ? null : Uri.tryParse(root);
    if (uri == null) return null;
    final url = uri.replace(queryParameters: {...uri.queryParameters, 'lang': languageCode, 'type': type});
    return SceneCaption(languageCode: languageCode, type: type, url: url.toString());
  }

  @override
  bool operator ==(Object other) => other is SceneCaption && other.url == url;

  @override
  int get hashCode => url.hashCode;
}

/// Per-scene data that is only needed while the scene is playing.
class SceneDetails {
  const SceneDetails({
    this.streams = const [],
    this.markers = const [],
    this.files = const [],
    this.spriteUrl,
    this.vttUrl,
    this.markerRanges = false,
    this.captions = const [],
  });

  final List<SceneStream> streams;

  /// Subtitles the server has for the scene.
  final List<SceneCaption> captions;

  /// The scene's files; the first is the one that plays.
  final List<SceneFile> files;

  /// Sorted by position.
  final List<SceneMarker> markers;

  /// Seek preview thumbnails: one sprite image plus a WebVTT file mapping
  /// time ranges to regions of it. Null when Stash hasn't generated them.
  final String? spriteUrl;
  final String? vttUrl;

  /// Whether the server knows marker end times (Stash 0.28+): then markers
  /// may be ranges, and new markers can get an end.
  final bool markerRanges;

  /// With the markers' end times from the optional query; [ends] null means
  /// the server doesn't support them.
  SceneDetails withMarkerEnds(Map<String, double?>? ends) => ends == null
      ? this
      : SceneDetails(
          streams: streams,
          captions: captions,
          files: files,
          spriteUrl: spriteUrl,
          vttUrl: vttUrl,
          markerRanges: true,
          markers: [for (final m in markers) ends.containsKey(m.id) ? m.withEnd(ends[m.id]) : m],
        );

  factory SceneDetails.fromGraphql(Query$FindSceneDetails$findScene s) => SceneDetails(
        spriteUrl: nonEmpty(s.paths.sprite),
        vttUrl: nonEmpty(s.paths.vtt),
        captions: [
          for (final c in s.captions ?? const <Query$FindSceneDetails$findScene$captions>[])
            ?SceneCaption.build(s.paths.caption, c.language_code, c.caption_type),
        ],
        streams: [
          for (final stream in s.sceneStreams)
            if (stream.url.isNotEmpty) SceneStream.fromGraphql(stream),
        ],
        markers: [for (final m in s.scene_markers) SceneMarker.fromFields(m)]
          ..sort((a, b) => a.seconds.compareTo(b.seconds)),
        files: [
          for (final f in s.files)
            if (f.path.isNotEmpty) SceneFile.fromGraphql(f),
        ],
      );

  /// The chapter that contains [seconds], if any: a ranged marker while
  /// [seconds] is inside its range, a moment until the next marker starts.
  /// The later start wins where they overlap.
  SceneMarker? markerAt(double seconds) {
    var latest = true;
    for (final m in markers.reversed) {
      if (m.seconds > seconds) continue;
      if (m.isRange) {
        if (m.containsInRange(seconds)) return m;
      } else if (latest) {
        return m;
      }
      latest = false;
    }
    return null;
  }
}
