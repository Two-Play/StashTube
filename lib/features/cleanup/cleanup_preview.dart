import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../core/config/theme.dart';
import '../../data/models/scene.dart';
import '../../data/repositories/stash_session.dart';
import '../player/player_providers.dart';
import '../player/preview_seek_bar.dart';
import 'preview_hops.dart';

/// The native side of a card's preview; a fake in tests.
abstract interface class PreviewEngine {
  Player get player;

  /// The video, transparent around its picture.
  Widget view(BoxFit fit);

  Future<void> get firstFrame;
}

class _MediaKitEngine implements PreviewEngine {
  @override
  final player = Player();
  late final _controller = VideoController(player);

  @override
  Widget view(BoxFit fit) => Video(controller: _controller, fit: fit, fill: Colors.transparent, controls: _noControls);

  @override
  Future<void> get firstFrame => _controller.waitUntilFirstFrameRendered;
}

/// media_kit's `NoVideoControls` is `null`, which `Video` ignores.
Widget _noControls(VideoState state) => const SizedBox.shrink();

final previewEngineProvider = Provider<PreviewEngine Function()>((ref) => _MediaKitEngine.new);

/// Plays a scene inside its clean-up card, in a player of its own, hopping
/// through it ([PreviewHops]) with a timeline to jump by hand. It is not
/// the app's main player: no resume position and no play count are saved.
/// The player lives as long as this widget.
class CleanupPreview extends ConsumerStatefulWidget {
  const CleanupPreview({
    super.key,
    required this.scene,
    required this.playing,
    required this.muted,
    required this.fit,
  });

  /// Its `streamUrl` must be set.
  final Scene scene;

  /// Whether it may play: not paused, and the page is on screen.
  final bool playing;
  final bool muted;
  final BoxFit fit;

  /// Cards swiped past quickly open nothing.
  static const openDelay = Duration(milliseconds: 300);

  @override
  ConsumerState<CleanupPreview> createState() => _CleanupPreviewState();
}

class _CleanupPreviewState extends ConsumerState<CleanupPreview> {
  Timer? _delay;
  late final AppLifecycleListener _lifecycle;

  /// The app is in the background. It draws no frames there, so this pauses
  /// the player itself instead of waiting for a rebuild.
  bool _hidden = false;
  PreviewEngine? _engine;
  final _subscriptions = <StreamSubscription<Object?>>[];
  late final _hops = PreviewHops(_seconds(widget.scene.duration));
  bool _opened = false;
  bool _shown = false;
  bool _scrubbing = false;

  static Duration _seconds(double seconds) => Duration(milliseconds: (seconds * 1000).round());

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _hidden = true;
        _apply();
      },
      onShow: () {
        _hidden = false;
        // Only after a frame: the lock may have engaged while hidden, which
        // [CleanupPreview.playing] tells once the page is rebuilt.
        WidgetsBinding.instance
          ..addPostFrameCallback((_) {
            if (mounted) _engine == null ? _open() : _apply();
          })
          ..scheduleFrame();
      },
    );
    _delay = Timer(CleanupPreview.openDelay, _open);
  }

  void _open() {
    // Waits until it may play: nothing loads behind another page.
    if (!mounted || !widget.playing || _engine != null) return;
    final engine = ref.read(previewEngineProvider)();
    final player = engine.player;
    final url = widget.scene.streamUrl!;
    setState(() => _engine = engine);
    _subscriptions.addAll([
      player.stream.position.listen(_onPosition),
      player.stream.duration.listen(_onDuration),
    ]);
    unawaited(player.setVolume(widget.muted ? 0 : 100));
    unawaited(player.setPlaylistMode(PlaylistMode.single));
    player
        .open(
          Media(url, httpHeaders: ref.read(authHeadersProvider).forUrl(url), start: _hops.start()),
          play: false,
        )
        .then((_) {
          if (!mounted) return;
          _opened = true;
          _apply();
        }, onError: (Object _) {});
    unawaited(
      engine.firstFrame.then((_) {
        if (mounted) setState(() => _shown = true);
      }),
    );
  }

  /// Stash didn't know the length; the player does.
  void _onDuration(Duration duration) {
    if (_hops.duration > Duration.zero || duration <= Duration.zero) return;
    setState(() => _hops.duration = duration);
    if (_hops.start() case final target?) unawaited(_engine!.player.seek(target));
  }

  void _onPosition(Duration position) {
    if (_scrubbing) return;
    final before = _hops.current;
    final target = _hops.onPosition(position);
    if (target != null) unawaited(_engine!.player.seek(target));
    if (_hops.current != before) setState(() {});
  }

  void _seekByHand(Duration target) {
    late final Duration to;
    setState(() => to = _hops.jump(target));
    unawaited(_engine!.player.seek(to));
  }

  /// Plays or pauses as [CleanupPreview.playing] says, once opened.
  void _apply() {
    final player = _engine?.player;
    if (player == null || !_opened) return;
    if (!widget.playing || _hidden) {
      if (player.state.playing) unawaited(player.pause());
      return;
    }
    // Never two videos at once. Only touched when there is one: reading the
    // provider would create the main player.
    if (ref.read(nowPlayingProvider) != null) unawaited(ref.read(playerProvider).pause());
    if (!player.state.playing) unawaited(player.play());
  }

  @override
  void didUpdateWidget(CleanupPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.muted != widget.muted) unawaited(_engine?.player.setVolume(widget.muted ? 0 : 100));
    if (oldWidget.playing == widget.playing) return;
    // Providers can't be changed during a build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_engine == null && widget.playing && !(_delay?.isActive ?? false)) {
        _open();
      } else {
        _apply();
      }
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _lifecycle.dispose();
    for (final s in _subscriptions) {
      s.cancel();
    }
    unawaited(_engine?.player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final engine = _engine;
    if (engine == null) return const SizedBox.shrink();
    return Stack(
      fit: StackFit.expand,
      children: [
        // The still below shows until the first frame, and if it fails.
        IgnorePointer(
          child: Opacity(opacity: _shown ? 1 : 0, child: engine.view(widget.fit)),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(color: AppColors.of(context).videoScrimSoft),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              child: PreviewSeekBar(
                sceneId: widget.scene.id,
                player: engine.player,
                // Loads the thumbnails only once touched.
                visible: false,
                stops: _hops.duration > Duration.zero ? PreviewHops.fractions : const [],
                currentStop: _hops.current,
                onSeek: _seekByHand,
                onInteractionStart: () => _scrubbing = true,
                onInteractionEnd: () => _scrubbing = false,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
