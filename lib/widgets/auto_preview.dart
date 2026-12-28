import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'animated_previews.dart';
import 'preview_video.dart';
import 'stash_image.dart';

/// Plays the animated preview of the first video fully shown in a list, a
/// few seconds after scrolling stopped, like YouTube. Wraps a scroll view;
/// the [AutoPreview]s of its thumbnails take part. Scrolling stops it, and
/// so do its [TickerMode] turning off (a hidden tab, the player open over
/// the list) and the app going to the background: a list nobody sees
/// shouldn't stream previews from the server.
class AutoPreviewScope extends StatefulWidget {
  const AutoPreviewScope({super.key, required this.child, this.delay = FeedPreviewDelayNotifier.standard});

  final Widget child;
  final Duration delay;

  @override
  State<AutoPreviewScope> createState() => _AutoPreviewScopeState();
}

class _AutoPreviewScopeState extends State<AutoPreviewScope> {
  final _active = ValueNotifier<_AutoPreviewState?>(null);
  final _tiles = <_AutoPreviewState>{};
  Timer? _timer;
  ValueListenable<TickerModeData>? _tickerMode;
  late final _lifecycle = AppLifecycleListener(onHide: _stop, onShow: _schedule);

  bool get _visible => _tickerMode?.value.enabled ?? true;

  @override
  void initState() {
    super.initState();
    _lifecycle;
    WidgetsBinding.instance.addPostFrameCallback((_) => _schedule());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tickerMode = TickerMode.getValuesNotifier(context);
    if (tickerMode == _tickerMode) return;
    _tickerMode?.removeListener(_onTickerMode);
    _tickerMode = tickerMode..addListener(_onTickerMode);
  }

  void _onTickerMode() => _visible ? _schedule() : _stop();

  @override
  void dispose() {
    _tickerMode?.removeListener(_onTickerMode);
    _lifecycle.dispose();
    _timer?.cancel();
    _active.dispose();
    super.dispose();
  }

  void _register(_AutoPreviewState tile) {
    _tiles.add(tile);
    // New tiles (a page loaded, the list built) can be the first shown.
    if (_active.value == null) _schedule();
  }

  void _unregister(_AutoPreviewState tile) {
    _tiles.remove(tile);
    if (_active.value == tile) _active.value = null;
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(widget.delay, _pick);
  }

  void _stop() {
    _timer?.cancel();
    _active.value = null;
  }

  /// The topmost (then leftmost) tile whose thumbnail is fully in view.
  void _pick() {
    if (!mounted || !_visible) return;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle == AppLifecycleState.hidden || lifecycle == AppLifecycleState.paused) return;
    final scope = context.findRenderObject();
    if (scope is! RenderBox || !scope.hasSize) return;
    final view = (scope.localToGlobal(Offset.zero) & scope.size).inflate(1);
    _AutoPreviewState? best;
    Rect? bestRect;
    for (final tile in _tiles) {
      final rect = tile.rect;
      if (rect == null || !view.contains(rect.topLeft) || !view.contains(rect.bottomRight)) continue;
      if (bestRect == null ||
          rect.top < bestRect.top - 1 ||
          ((rect.top - bestRect.top).abs() <= 1 && rect.left < bestRect.left)) {
        best = tile;
        bestRect = rect;
      }
    }
    _active.value = best;
  }

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollStartNotification || (n is ScrollUpdateNotification && n.dragDetails != null)) _stop();
    if (n is ScrollEndNotification) _schedule();
    return false;
  }

  @override
  Widget build(BuildContext context) => _AutoPreviewInherited(
    scope: this,
    child: NotificationListener<ScrollNotification>(onNotification: _onScroll, child: widget.child),
  );
}

class _AutoPreviewInherited extends InheritedWidget {
  const _AutoPreviewInherited({required this.scope, required super.child});

  final _AutoPreviewScopeState scope;

  @override
  bool updateShouldNotify(_AutoPreviewInherited old) => old.scope != scope;
}

/// A thumbnail that plays [url] (an animated WebP preview), or [videoUrl]
/// with [PreviewSource.video], over [child] while it is the
/// [AutoPreviewScope]'s pick. Just [child] without a scope, without a
/// preview, or when previews are off.
class AutoPreview extends ConsumerStatefulWidget {
  const AutoPreview({super.key, required this.url, this.videoUrl, this.fit = BoxFit.cover, required this.child});

  final String? url;

  /// How the preview fills the thumbnail, like the still under it.
  final BoxFit fit;
  final String? videoUrl;
  final Widget child;

  @override
  ConsumerState<AutoPreview> createState() => _AutoPreviewState();
}

class _AutoPreviewState extends ConsumerState<AutoPreview> {
  _AutoPreviewScopeState? _scope;

  /// Where the thumbnail is on screen.
  Rect? get rect {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = context.dependOnInheritedWidgetOfExactType<_AutoPreviewInherited>()?.scope;
    if (scope == _scope) return;
    _scope?._unregister(this);
    _scope = scope;
    if (_hasPreview) scope?._register(this);
  }

  /// With either URL: the preview source can change later.
  bool get _hasPreview => widget.url != null || widget.videoUrl != null;

  /// A list that changes (a scene deleted, reloaded) gives the thumbnail
  /// another scene.
  @override
  void didUpdateWidget(AutoPreview old) {
    super.didUpdateWidget(old);
    if (old.url == widget.url && old.videoUrl == widget.videoUrl) return;
    if (_hasPreview == (old.url != null || old.videoUrl != null)) return;
    // Not while building: the scope's pick rebuilds the thumbnails.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _hasPreview ? _scope?._register(this) : _scope?._unregister(this);
    });
  }

  @override
  void dispose() {
    _scope?._unregister(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = _scope;
    final video = ref.watch(previewSourceProvider) == PreviewSource.video;
    final url = video ? widget.videoUrl : widget.url;
    if (scope == null || url == null || !previewsPlay(context, ref, feedPreviewsProvider)) return widget.child;
    return ValueListenableBuilder<_AutoPreviewState?>(
      valueListenable: scope._active,
      child: widget.child,
      builder: (_, active, child) => Stack(
        fit: StackFit.expand,
        children: [
          child!,
          // Loops by itself; the thumbnail shows until it loaded, and if
          // it fails.
          if (active == this)
            video ? PreviewVideo(url, key: ValueKey(url), fit: widget.fit) : StashImage(url, fit: widget.fit, standIn: const SizedBox.shrink()),
        ],
      ),
    );
  }
}
