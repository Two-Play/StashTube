import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import '../../core/config/theme.dart';

import '../../core/utils/format.dart';
import '../../core/pagination/paged_notifier.dart';
import '../../core/pagination/paging_mode.dart';
import '../../data/models/image_item.dart';
import '../../data/models/list_queries.dart';
import '../../l10n/l10n.dart';
import '../../data/providers.dart';
import '../../data/repositories/stash_session.dart';
import '../../widgets/app_orientation.dart';
import '../../widgets/layout_freeze.dart';
import '../player/player_providers.dart';
import '../shell/navigation.dart';
import 'gallery_page.dart';
import 'image_actions.dart';
import 'image_info.dart';
import 'image_video.dart';
import '../../widgets/stash_image.dart';

/// Fullscreen image viewer: swipe between images, pinch or double tap to
/// zoom, tap to toggle the info overlay (with the performers), "i" for the
/// image's details (or swipe up), swipe down (not zoomed in) to close. Loads more images
/// when nearing the end. A video file among the images (#64) plays on its
/// page, looping, with play/pause, a position slider and mute in the
/// overlay.
class ImageViewerPage extends ConsumerStatefulWidget {
  const ImageViewerPage({super.key, required this.query, required this.initialIndex});

  final ImageQuery query;
  final int initialIndex;

  /// The viewer's route: it fades in and lets the page below show through
  /// while it is swiped down.
  static Route<void> route({required ImageQuery query, required int initialIndex}) =>
      _ViewerRoute(builder: (_) => ImageViewerPage(query: query, initialIndex: initialIndex));

  @override
  ConsumerState<ImageViewerPage> createState() => _ImageViewerPageState();
}

/// Opens the viewer on [query]'s image at [index] (0-based), loading the
/// list's pages up to it first (a gallery chapter far down the list), or
/// with numbered pages going to its page.
Future<void> openImageViewerAt(BuildContext context, WidgetRef ref, ImageQuery query, int index) async {
  final provider = imageListProvider(query);
  final container = ProviderScope.containerOf(context, listen: false);
  final paged = container.read(pagingModeProvider) == PagingMode.pages;
  // Keeps the list until the viewer shows it: the grid may show another one
  // (filtered, sorted).
  final list = container.listen(provider, (_, _) {});
  try {
    await _openImageViewerAt(context, container, query, index, paged: paged);
  } finally {
    list.close();
  }
}

Future<void> _openImageViewerAt(
  BuildContext context,
  ProviderContainer container,
  ImageQuery query,
  int index, {
  required bool paged,
}) async {
  final provider = imageListProvider(query);
  var state = await container.read(provider.future);
  if (paged) {
    final page = index ~/ PagedNotifier.pageSize + 1;
    await container.read(provider.notifier).goToPage(page);
    state = container.read(provider).value ?? state;
    // The page could not be loaded: not another image instead.
    if (state.page != page) return;
    index %= PagedNotifier.pageSize;
  }
  while (!paged && state.items.length <= index && state.hasMore) {
    await container.read(provider.notifier).loadMore(retry: true);
    final next = container.read(provider).value;
    if (next == null || next.items.length == state.items.length) break;
    state = next;
  }
  if (!context.mounted || state.items.isEmpty) return;
  await Navigator.of(context, rootNavigator: true)
      .push(ImageViewerPage.route(query: query, initialIndex: index.clamp(0, state.items.length - 1)));
}

class _ImageViewerPageState extends ConsumerState<ImageViewerPage> with SingleTickerProviderStateMixin {
  late final _pageController = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;
  bool _showOverlay = true;
  bool _zoomed = false;

  /// How far the image was swiped down to close the viewer, in pixels.
  late final AnimationController _dismiss = AnimationController.unbounded(vsync: this);

  /// Fingers on the screen: a second one (pinching) ends a swipe down.
  int _pointers = 0;
  bool _dismissing = false;
  bool _closing = false;

  /// A swipe this far down (of the height), or a fling, closes the viewer.
  static const _closeFraction = 0.15;

  /// A swipe up this far (after the resistance), or a fling up, opens the
  /// image's info.
  static const _infoDistance = 30.0;

  /// Plays the current page's video, if it is one; created for the first.
  Player? _videoPlayer;
  VideoController? _videoController;

  /// The image [_videoPlayer] plays; null: none (stopped).
  String? _videoId;

  /// A phone may turn sideways while a wide video shows (else the app
  /// stays portrait there); the lists behind keep their layout meanwhile.
  bool _turnable = false;

  static const _anyOrientation = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  void _setTurnable(bool turnable) {
    if (turnable == _turnable || !AppOrientation.isPhone) return;
    _turnable = turnable;
    if (turnable) {
      shellLayoutHold.hold();
      unawaited(AppOrientation.turnTo(_anyOrientation));
    } else {
      // Upright again first, then the lists may lay out anew.
      unawaited(AppOrientation.turnTo(null).whenComplete(() => shellLayoutHold.releaseLater(const Duration(seconds: 1))));
    }
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _setTurnable(false);
    _videoPlayer?.dispose();
    _dismiss.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _index = index;
      _zoomed = false;
    });
    final state = ref.read(imageListProvider(widget.query)).current;
    if (state != null && index >= state.items.length - 5) {
      // The viewer has no "try again" button: paging on retries a failed page.
      ref.read(imageListProvider(widget.query).notifier).loadMore(retry: true);
    }
  }

  void _onDismissStart(DragStartDetails details) {
    if (_pointers > 1) return;
    _dismiss.stop();
    _dismissing = true;
  }

  void _onDismissUpdate(DragUpdateDetails details) {
    if (!_dismissing) return;
    if (_pointers > 1) {
      // A second finger: this is a pinch, not a swipe.
      _dismissing = false;
      _springBack();
      return;
    }
    final dy = details.primaryDelta ?? 0;
    // Up only with resistance (it opens the info); only down closes.
    _dismiss.value += _dismiss.value < 0 || (_dismiss.value == 0 && dy < 0) ? dy * 0.25 : dy;
  }

  void _onDismissEnd(DragEndDetails details) {
    if (!_dismissing) return;
    _dismissing = false;
    final height = MediaQuery.sizeOf(context).height;
    final velocity = details.primaryVelocity ?? 0;
    if (_dismiss.value < 0 && (velocity < -500 || _dismiss.value < -_infoDistance)) {
      // Swiped up: the image's details.
      _springBack();
      final items = ref.read(imageListProvider(widget.query)).current?.items ?? const <ImageItem>[];
      if (_index < items.length) _showInfo(items[_index]);
      return;
    }
    final close = velocity > 700 || (_dismiss.value > height * _closeFraction && velocity > -300);
    close ? _close(height) : _springBack();
  }

  void _onDismissCancel() {
    if (!_dismissing) return;
    _dismissing = false;
    _springBack();
  }

  void _springBack() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _dismiss.value = 0;
    } else {
      _dismiss.animateTo(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOutBack);
    }
  }

  Future<void> _close(double height) async {
    if (_closing) return;
    _closing = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Gone at once, without the route's fade either.
      final route = ModalRoute.of(context);
      route == null ? Navigator.of(context).pop() : Navigator.of(context).removeRoute(route);
      return;
    }
    await _dismiss.animateTo(height, duration: const Duration(milliseconds: 180), curve: Curves.easeIn);
    if (mounted) Navigator.of(context).pop();
  }

  /// Shows [image]'s info sheet, and the page tapped there. The viewer
  /// covers the shell (and the player), so like the performer chips it
  /// closes and the page opens in the current tab, where back leads to
  /// the grid the viewer came from.
  Future<void> _showInfo(ImageItem image) async {
    final link = await showImageInfoSheet(
      context,
      image.id,
      actions: ImageQuickActions(image: image, query: widget.query, viewerRef: ref, onDeleted: _onDeleted),
    );
    if (link == null || !mounted) return;
    switch (link.target) {
      case ImageInfoTarget.performer:
        openPerformer(ref, link.id);
      case ImageInfoTarget.studio:
        openStudio(ref, link.id);
      case ImageInfoTarget.tag:
        openTag(ref, link.id);
      case ImageInfoTarget.gallery:
        // Opened from that gallery: closing the viewer is enough.
        if (link.id != widget.query.galleryId) openPage(ref, GalleryPage(galleryId: link.id));
    }
    Navigator.of(context).pop();
  }

  /// Plays [current] if it is a video, else stops the player.
  void _syncVideo(ImageItem? current) {
    final url = current?.imageUrl;
    final id = current != null && current.isVideo && url != null ? current.id : null;
    _setTurnable(id != null && (current!.aspect ?? 0) > 1.05);
    if (id == _videoId) return;
    _videoId = id;
    if (id == null || url == null) {
      _videoPlayer?.stop();
      return;
    }
    final player = _videoPlayer ??= Player();
    _videoController ??= VideoController(player);
    // Not over the main player's sound.
    if (ref.read(nowPlayingProvider) != null) ref.read(playerProvider).pause();
    player
      ..setPlaylistMode(PlaylistMode.single)
      ..open(Media(url, httpHeaders: ref.read(authHeadersProvider).forUrl(url))).ignore();
  }

  /// The list's clips as shorts, from [clip]; in the current tab, behind the
  /// viewer, which closes.
  void _playAsShorts(ImageItem clip) {
    final state = ref.read(imageListProvider(widget.query)).current;
    if (state == null) return;
    _videoPlayer?.pause();
    openImageClipsAsShorts(ref, widget.query, state, at: clip, title: context.l10n.imagesClips);
    Navigator.of(context).pop();
  }

  /// The current image's menu.
  void _showMenu(ImageItem image) =>
      showImageMenu(context, ref, image: image, query: widget.query, index: _index, onDeleted: _onDeleted);

  /// After a delete the next image takes its place; the viewer closes with
  /// the last one.
  void _onDeleted() {
    if (!mounted) return;
    final items = ref.read(imageListProvider(widget.query)).current?.items ?? const <ImageItem>[];
    if (items.isEmpty) {
      Navigator.of(context).pop();
    } else if (_index >= items.length) {
      setState(() => _index = items.length - 1);
      _pageController.jumpToPage(_index);
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(imageListProvider(widget.query)).current?.items ?? const <ImageItem>[];
    final current = _index < items.length ? items[_index] : null;
    _syncVideo(current);

    final pages = PageView.builder(
      controller: _pageController,
      // While zoomed in, horizontal drags pan the image instead of paging.
      physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
      itemCount: items.length,
      onPageChanged: _onPageChanged,
      itemBuilder: (_, i) => items[i].isVideo
          // Its own taps: double taps skip instead of zooming.
          ? ImageVideoPage(
              image: items[i],
              controller: items[i].id == _videoId ? _videoController : null,
              onTap: () => setState(() => _showOverlay = !_showOverlay),
              onZoomChanged: (zoomed) {
                if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
              },
            )
          : GestureDetector(
              onTap: () => setState(() => _showOverlay = !_showOverlay),
              child: _ZoomableImage(
                image: items[i],
                onZoomChanged: (zoomed) {
                  if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
                },
              ),
            ),
    );
    final overlay = AnimatedOpacity(
      opacity: _showOverlay ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: IgnorePointer(
        ignoring: !_showOverlay,
        child: _Overlay(
          image: current,
          position: _index + 1,
          total: items.length,
          video: current != null && current.id == _videoId ? _videoPlayer : null,
          onInfo: current == null ? null : () => _showInfo(current),
          onMenu: current == null ? null : () => _showMenu(current),
          onPlayAsShorts: current == null || !current.isVideo ? null : () => _playAsShorts(current),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Listener(
        onPointerDown: (_) => _pointers++,
        onPointerUp: (_) => _pointers--,
        onPointerCancel: (_) => _pointers--,
        // Vertical drags close the viewer unless zoomed in, where they pan.
        // They win over the zoom's one-finger pan (it needs a longer move)
        // and leave horizontal drags to the pages.
        child: GestureDetector(
          onVerticalDragStart: _zoomed ? null : _onDismissStart,
          onVerticalDragUpdate: _zoomed ? null : _onDismissUpdate,
          onVerticalDragEnd: _zoomed ? null : _onDismissEnd,
          onVerticalDragCancel: _zoomed ? null : _onDismissCancel,
          child: AnimatedBuilder(
            animation: _dismiss,
            builder: (context, _) {
              final dy = _dismiss.value;
              final height = MediaQuery.sizeOf(context).height;
              final progress = height == 0 ? 0.0 : (dy.abs() / (height * 0.5)).clamp(0.0, 1.0);
              return ColoredBox(
                color: Colors.black.withValues(alpha: 1 - progress),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Transform.translate(
                      offset: Offset(0, dy),
                      child: Transform.scale(scale: 1 - progress * 0.15, child: pages),
                    ),
                    Opacity(opacity: 1 - progress, child: overlay),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Fades in, without hiding the page below (seen while swiping the viewer
/// away); no animation with reduced motion.
class _ViewerRoute extends PageRoute<void> {
  _ViewerRoute({required this.builder});

  final WidgetBuilder builder;

  @override
  bool get opaque => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 200);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      MediaQuery.disableAnimationsOf(context) ? child : FadeTransition(opacity: animation, child: child);
}

class _ZoomableImage extends StatefulWidget {
  const _ZoomableImage({required this.image, required this.onZoomChanged});

  final ImageItem image;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage> with SingleTickerProviderStateMixin {
  static const _doubleTapScale = 2.5;

  final _transform = TransformationController();
  late final AnimationController _animation = AnimationController(vsync: this, duration: const Duration(milliseconds: 220))
    ..addListener(() => _transform.value = _zoomTween!.transform(Curves.easeOut.transform(_animation.value)));
  Matrix4Tween? _zoomTween;
  Offset _doubleTapAt = Offset.zero;

  @override
  void dispose() {
    _animation.dispose();
    _transform.dispose();
    super.dispose();
  }

  bool get _isZoomed => _transform.value.getMaxScaleOnAxis() > 1.01;

  /// Zooms in around the tapped point, or back out when already zoomed.
  void _onDoubleTap() {
    final zoomIn = !_isZoomed;
    final p = _doubleTapAt;
    final end = zoomIn
        ? (Matrix4.diagonal3Values(_doubleTapScale, _doubleTapScale, 1)
            ..setTranslationRaw(-p.dx * (_doubleTapScale - 1), -p.dy * (_doubleTapScale - 1), 0))
        : Matrix4.identity();
    _zoomTween = Matrix4Tween(begin: _transform.value, end: end);
    _animation.forward(from: 0);
    widget.onZoomChanged(zoomIn);
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.image.imageUrl ?? widget.image.thumbnailUrl;
    return GestureDetector(
      onDoubleTapDown: (details) => _doubleTapAt = details.localPosition,
      onDoubleTap: _onDoubleTap,
      child: InteractiveViewer(
        transformationController: _transform,
        maxScale: 5,
        onInteractionStart: (_) => _animation.stop(),
        onInteractionEnd: (_) => widget.onZoomChanged(_isZoomed),
        child: Center(
          child: url == null
              ? const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 64)
              // Blur-up: the (usually cached) thumbnail first, then the full
              // image at full resolution so zooming stays sharp.
              : StashImage(
                  url,
                  previewUrl: url == widget.image.thumbnailUrl ? null : widget.image.thumbnailUrl,
                  fit: BoxFit.contain,
                  decodeAtDisplaySize: false,
                  fallbackIcon: Icons.broken_image_outlined,
                ),
        ),
      ),
    );
  }
}

class _Overlay extends ConsumerWidget {
  const _Overlay({
    required this.image,
    required this.position,
    required this.total,
    this.video,
    this.onInfo,
    this.onMenu,
    this.onPlayAsShorts,
  });

  final ImageItem? image;
  final int position;
  final int total;

  /// The current page's video player, if it is a video.
  final Player? video;

  /// For a video: the list's clips as shorts.
  final VoidCallback? onPlayAsShorts;
  final VoidCallback? onInfo;

  /// Rate, edit, delete, ... ([showImageMenu]).
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = this.image;
    final l = context.l10n;
    final meta = [
      image?.studio?.name ?? l.unknownStudio,
      if (image?.date != null) formatDate(image!.date!),
    ].join(' \u2022 ');

    final scrim = AppColors.of(context).videoScrim;

    return Column(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [scrim, Colors.transparent],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                const BackButton(color: Colors.white),
                Expanded(
                  child: Text(
                    total == 0 ? '' : '$position / ${formatNumber(total)}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                if (onPlayAsShorts != null)
                  IconButton(
                    icon: const Icon(Icons.slow_motion_video, color: Colors.white),
                    tooltip: l.imagesPlayAsShorts,
                    onPressed: onPlayAsShorts,
                  ),
                if (onInfo != null)
                  IconButton(
                    icon: const Icon(Icons.info_outline, color: Colors.white),
                    tooltip: l.imageInfo,
                    onPressed: onInfo,
                  ),
                if (onMenu != null)
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    tooltip: l.imageMenu,
                    onPressed: onMenu,
                  ),
              ],
            ),
          ),
        ),
        const Spacer(),
        if (image != null)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [scrim, Colors.transparent],
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.l, AppSpacing.xl, AppSpacing.l, AppSpacing.l),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (video case final player?) ImageVideoBar(player: player),
                      Text(
                        image.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: AppTextSize.overlayTitle,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(meta, style: const TextStyle(color: Colors.white70)),
                      const SizedBox(height: AppSpacing.m),
                      Wrap(
                        spacing: AppSpacing.s,
                        runSpacing: AppSpacing.s,
                        children: [
                          if (image.performers.isEmpty) _PerformerChip(name: l.unknownPerformer),
                          for (final performer in image.performers)
                            _PerformerChip(
                              name: performer.name,
                              imageUrl: performer.imageUrl,
                              // The viewer covers the shell, so close it to
                              // show the performer page in the current tab.
                              onTap: () {
                                openPerformer(ref, performer.id);
                                Navigator.of(context).pop();
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PerformerChip extends StatelessWidget {
  const _PerformerChip({required this.name, this.imageUrl, this.onTap});

  final String name;
  final String? imageUrl;

  /// Null for "unknown performer".
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white24,
    shape: const StadiumBorder(),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.xs, AppSpacing.m, AppSpacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ChannelAvatar(name: onTap == null ? '?' : name, imageUrl: imageUrl, radius: 14),
            const SizedBox(width: AppSpacing.s),
            Text(name, style: TextStyle(color: onTap == null ? Colors.white70 : Colors.white)),
          ],
        ),
      ),
    ),
  );
}
