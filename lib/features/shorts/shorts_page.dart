import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../core/config/haptics.dart';
import '../../core/config/theme.dart';
import '../../core/utils/format.dart';
import '../../data/repositories/stash_repository.dart';
import '../../data/repositories/stash_session.dart';
import '../../l10n/l10n.dart';
import '../../widgets/hold_detector.dart';
import '../../widgets/scene_card.dart';
import '../../widgets/stash_image.dart';
import '../../widgets/status_views.dart';
import '../library/watch_later.dart';
import '../player/player_controls.dart';
import '../player/player_providers.dart';
import '../player/preview_seek_bar.dart';
import '../player/scene_edits.dart';
import '../settings/settings_button.dart';
import '../security/app_lock.dart';
import '../shell/navigation.dart';
import 'short.dart';
import 'shorts_feed.dart';
import 'shorts_settings.dart';
import 'shorts_settings_sheet.dart';

/// How long a short's info and the shorts/loops switch show after a swipe
/// before they fade out (until the short is paused).
const kShortsInfoTimeout = Duration(seconds: 2);

/// True while the shorts are on screen; the shell then hides the miniplayer.
class ShortsActiveNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool active) {
    // The shorts report leaving a moment after their disposal, which can be
    // after the whole app went (the end of the screenshot run).
    if (ref.mounted && state != active) state = active;
  }
}

final shortsActiveProvider = NotifierProvider<ShortsActiveNotifier, bool>(ShortsActiveNotifier.new);

/// True while the shorts are shown in fullscreen (UI hidden); the shell
/// then also hides the navigation bar.
final shortsFullscreenProvider = NotifierProvider<ShortsActiveNotifier, bool>(ShortsActiveNotifier.new);

/// Snappier than the default page physics, so the next short settles fast.
class _FastPageScrollPhysics extends PageScrollPhysics {
  const _FastPageScrollPhysics({super.parent});

  @override
  _FastPageScrollPhysics applyTo(ScrollPhysics? ancestor) => _FastPageScrollPhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => const SpringDescription(mass: 0.5, stiffness: 500, damping: 32);
}

/// "Full video": the whole scene in the main player, where the short is at
/// [position] (its player's; a marker's clip counts from the marker's
/// start). Without a position a marker opens at its start and a whole
/// video at its resume point.
void playFullVideo(WidgetRef ref, Short short, {Duration? position}) {
  final start = short.start;
  final at = position == null && start == null ? null : (start ?? Duration.zero) + (position ?? Duration.zero);
  ref.read(nowPlayingProvider.notifier).play(short.scene, at: at == null ? null : at.inMilliseconds / 1000);
}

/// Whether the app's main player is playing.
final _mainPlayingProvider = StreamProvider.autoDispose<bool>((ref) => ref.watch(playerProvider).stream.playing);

/// TikTok/Shorts-style feed (4.17): one short video per page, swiped
/// vertically, looping, with the chosen tags shown more often.
///
/// Has its own small pool of players next to the app's main player: the
/// current short plays, its neighbours are opened paused so swiping starts
/// them without delay. Plays only while its tab and route are on top, the
/// main player isn't open and the app is visible. Meanwhile the shell hides
/// the miniplayer and the main player is paused.
class ShortsPage extends ConsumerStatefulWidget {
  const ShortsPage({super.key, this.initialIndex = 0, this.source = const ShortsSource.feed()});

  /// The short to start with, e.g. the one tapped on the home page.
  final int initialIndex;

  /// The mixed feed, or e.g. one performer's short videos.
  final ShortsSource source;

  @override
  ConsumerState<ShortsPage> createState() => _ShortsPageState();
}

class _ShortsPageState extends ConsumerState<ShortsPage> {
  static const _poolSize = 3;

  /// The feed playing: the tab's follows the shorts/loops switch
  /// ([shortsModeProvider]); switching swaps it in place.
  late ShortsSource _source = _sourceFor(ref.read(shortsModeProvider));

  ShortsSource _sourceFor(ShortsMode mode) =>
      widget.source.isFeed && mode == ShortsMode.loops ? const ShortsSource.loops() : widget.source;

  NotifierProvider<ShortsFeedNotifier, ShortsFeedState> get _feed => shortsFeedFamily(_source);

  /// The tab this page lives in; it stays mounted (IndexedStack) while
  /// another tab is shown. Found through the tab's navigator, because the
  /// page can be a tab's root or pushed onto any tab.
  AppTab? _tabOf(BuildContext context) {
    final navigator = Navigator.maybeOf(context);
    for (final entry in ref.watch(tabNavigatorKeysProvider).entries) {
      if (entry.value.currentState == navigator) return entry.key;
    }
    return null;
  }
  // Not restored from page storage: a new feed starts at its first short.
  // Created on first use, so it starts at a short jumped to before.
  late final _pageController = PageController(initialPage: _index, keepPage: false);
  late final AppLifecycleListener _lifecycle;
  late final ValueNotifier<double> _miniplayerHeight;
  late final ShortsActiveNotifier _active = ref.read(shortsActiveProvider.notifier);
  late final ShortsActiveNotifier _fullscreenNotifier = ref.read(shortsFullscreenProvider.notifier);

  List<Player>? _players;
  List<VideoController>? _controllers;
  /// The [Short.key] each player has open.
  final _slotShort = List<String?>.filled(_poolSize, null);

  /// Whether the slot's `open` finished. media_kit's `open(play: false)`
  /// pauses only once the file is loaded, so a `play()` sent earlier would
  /// be undone: playback starts after this.
  final _slotReady = List<bool>.filled(_poolSize, false);
  late int _index = widget.initialIndex;

  /// Only loads and creates players once the page was shown the first time.
  bool _started = false;
  bool _visible = false;

  /// Paused by a tap, or because the main player started playing.
  bool _paused = false;
  bool _muted = false;

  /// Hides the UI (and the navigation bar and system bars) for the video.
  bool _fullscreen = false;
  bool _immersive = false;
  bool _appVisible = true;
  bool _mainExpanded = false;

  /// "Full video" opened the main player; the shorts wait until it is
  /// collapsed again.
  bool _handedToPlayer = false;

  /// The shorts/loops switch (or title) shows for [kShortsInfoTimeout]
  /// after a swipe, then fades out until the short is paused.
  bool _titleShown = true;
  Timer? _titleTimer;

  /// Counts swipes: each one shows the current short's info again.
  int _revealTick = 0;

  StreamSubscription<Duration>? _positionSub;
  String? _watchedShort;
  final _counted = <String>{};

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onShow: () => setState(() => _appVisible = true),
      onHide: () => setState(() => _appVisible = false),
    );
    _miniplayerHeight = ref.read(miniplayerHeightProvider)..addListener(_onMiniplayerHeight);
  }

  @override
  void dispose() {
    // Not during the tree's teardown: providers can't change then.
    final active = _active;
    final fullscreen = _fullscreenNotifier;
    Future.microtask(() {
      active.set(false);
      fullscreen.set(false);
    });
    if (_immersive) SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _miniplayerHeight.removeListener(_onMiniplayerHeight);
    _lifecycle.dispose();
    _titleTimer?.cancel();
    _positionSub?.cancel();
    _pageController.dispose();
    for (final player in _players ?? const <Player>[]) {
      player.dispose();
    }
    super.dispose();
  }

  void _onMiniplayerHeight() {
    final expanded = _miniplayerHeight.value > kMiniPlayerHeight + 1;
    if (expanded == _mainExpanded) return;
    setState(() {
      _mainExpanded = expanded;
      // Collapsing the player returns to the shorts.
      if (!expanded) _handedToPlayer = false;
    });
  }

  void _openFullVideo(Short short) {
    setState(() => _handedToPlayer = true);
    _active.set(false);
    // Continues where the short is (it is paused once the player covers it).
    final slot = _slot(_index);
    final player = _slotReady[slot] && _slotShort[slot] == short.key ? (_players?[slot]) : null;
    playFullVideo(ref, short, position: player?.state.position);
  }

  int _slot(int index) => index % _poolSize;

  /// Opens the current short and its neighbours in the pool's players.
  void _sync(List<Short> items) {
    if (items.isEmpty) return;
    final players = _players ??= [
      for (var i = 0; i < _poolSize; i++) Player()..setPlaylistMode(PlaylistMode.single),
    ];
    _controllers ??= [for (final p in players) VideoController(p)];

    var reassigned = false;
    for (var i = _index - 1; i <= _index + 1; i++) {
      if (i < 0 || i >= items.length) continue;
      final short = items[i];
      final slot = _slot(i);
      if (_slotShort[slot] == short.key) continue;
      _slotShort[slot] = short.key;
      _slotReady[slot] = false;
      reassigned = true;
      final player = players[slot];
      unawaited(player.setVolume(_muted ? 0 : 100));
      player
          .open(
            // A marker opens only its clip (Short.playbackUrl), from 0.
            Media(short.playbackUrl!, httpHeaders: ref.read(authHeadersProvider).forUrl(short.playbackUrl!)),
            play: false,
          )
          .then((_) {
        if (!mounted || _slotShort[slot] != short.key) return;
        _slotReady[slot] = true;
        _applyPlayback();
      }, onError: (Object _) {});
    }
    if (reassigned) setState(() {});
    // The first shorts arrived: the title fades out after a moment.
    if (_titleTimer == null) _reveal();
    if (_index < items.length) _watchPosition(items[_index]);
    _applyPlayback();
  }

  /// Plays the current short if it may play; pauses all others.
  void _applyPlayback() {
    final players = _players;
    if (players == null) return;
    final current = _slot(_index);
    for (var slot = 0; slot < _poolSize; slot++) {
      final player = players[slot];
      final play = slot == current && _slotReady[slot] && _visible && !_paused;
      if (play && !player.state.playing) {
        player.play();
      } else if (!play && player.state.playing) {
        player.pause();
      }
    }
  }

  /// Shows the title and the current short's info again; both fade out
  /// after a moment.
  void _reveal() {
    _titleTimer?.cancel();
    _titleTimer = Timer(kShortsInfoTimeout, () {
      if (mounted) setState(() => _titleShown = false);
    });
    setState(() {
      _titleShown = true;
      _revealTick++;
    });
  }

  void _onPageChanged(int index, List<Short> items) {
    Haptics.selection();
    setState(() {
      _index = index;
      _paused = false;
    });
    // Start the short from the beginning when coming back to it.
    final slot = _slot(index);
    if (_slotReady[slot]) _players?[slot].seek(Duration.zero);
    _sync(items);
    final feed = ref.read(_feed);
    if (index >= feed.items.length - 5) ref.read(_feed.notifier).loadMore();
  }

  /// Counts a play of its scene once the short was watched halfway (at
  /// most 15 s).
  void _watchPosition(Short short) {
    if (_watchedShort == short.key) return;
    _watchedShort = short.key;
    _positionSub?.cancel();
    final scene = short.scene;
    final player = _players?[_slot(_index)];
    // A gallery's clip is no scene: nothing to count.
    if (player == null || short.isImage || _counted.contains(scene.id)) return;
    // Positions run from 0 for a marker's clip too (Short.playbackUrl).
    final threshold = Duration(milliseconds: (short.duration * 500).round().clamp(1000, 15000));
    _positionSub = player.stream.position.listen((position) {
      if (position < threshold || !_counted.add(scene.id)) return;
      _positionSub?.cancel();
      unawaited(ref.read(stashRepositoryProvider).addPlay(scene.id).catchError((Object _) {}));
    });
  }

  void _togglePause() {
    Haptics.light();
    setState(() => _paused = !_paused);
    // Playing a short again takes over from the main player.
    if (!_paused && ref.read(nowPlayingProvider) != null) ref.read(playerProvider).pause();
    _applyPlayback();
  }

  void _toggleFullscreen() {
    Haptics.selection();
    setState(() => _fullscreen = !_fullscreen);
  }

  /// Applies fullscreen to the shell and the system bars while visible.
  void _applyFullscreen() {
    final immersive = _visible && _fullscreen;
    _fullscreenNotifier.set(immersive);
    if (immersive == _immersive) return;
    _immersive = immersive;
    SystemChrome.setEnabledSystemUIMode(immersive ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
  }

  void _toggleMute() {
    setState(() => _muted = !_muted);
    for (final player in _players ?? const <Player>[]) {
      player.setVolume(_muted ? 0 : 100);
    }
  }

  /// The shell hides the miniplayer while the shorts are shown, so the
  /// main player pauses.
  void _onVisibilityChanged(bool visible) {
    if (visible && ref.read(nowPlayingProvider) != null) ref.read(playerProvider).pause();
    _visible = visible;
    // Back on the shorts (another tab, a page, the player): the switch and
    // the info show again for a moment. Not during this build.
    if (visible && _titleTimer != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reveal();
      });
    }
  }

  void _resetFeed() {
    _slotShort.fillRange(0, _poolSize, null);
    _slotReady.fillRange(0, _poolSize, false);
    _watchedShort = null;
    _index = 0;
    if (_pageController.hasClients) _pageController.jumpToPage(0);
  }

  /// Switches between shorts and loops: the pool's players open the new
  /// feed's first shorts.
  void _onModeChanged(ShortsMode mode) {
    final source = _sourceFor(mode);
    if (source == _source) return;
    _positionSub?.cancel();
    setState(() {
      _source = source;
      _paused = false;
      _resetFeed();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.source.isFeed) ref.listen(shortsModeProvider, (_, mode) => _onModeChanged(mode));
    final nowPlaying = ref.watch(nowPlayingProvider);
    final mainCovers = nowPlaying != null && (_mainExpanded || _handedToPlayer);
    final tab = _tabOf(context);
    final visible = (tab == null || ref.watch(currentTabProvider) == tab) &&
        (ModalRoute.of(context)?.isCurrent ?? true) &&
        !ref.watch(settingsOpenProvider) &&
        _appVisible &&
        // Nothing plays behind the lock screen.
        !ref.watch(appLockedProvider) &&
        !mainCovers;
    if (visible != _visible) _onVisibilityChanged(visible);
    if (visible) _started = true;

    if (nowPlaying != null) {
      ref.listen(_mainPlayingProvider, (_, next) {
        if (next.value == true && _visible && !_paused) setState(() => _paused = true);
      });
    }

    final theme = AppTheme.dark(ref.watch(accentColorProvider));
    final feed = _started ? ref.watch(_feed) : const ShortsFeedState(isLoading: true);
    final items = feed.items;
    if (_started) {
      ref.listen(_feed, (previous, next) {
        // A new feed (settings changed, refresh): back to the first short.
        if (previous != null && previous.items.isNotEmpty && next.items.isEmpty) _resetFeed();
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _active.set(_visible);
      _applyFullscreen();
      _sync(items);
    });

    return Theme(
      data: theme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Colors.black,
          // Full size even without a page view: the top bar alone would
          // make the stack only as tall as itself.
          body: SizedBox.expand(
            child: Stack(
              children: [
                if (items.isNotEmpty)
                  NotificationListener<ScrollStartNotification>(
                    // Every swipe shows the info again, even back to the same short.
                    onNotification: (_) {
                      _reveal();
                      return false;
                    },
                    child: PageView.builder(
                    controller: _pageController,
                    scrollDirection: Axis.vertical,
                    physics: const _FastPageScrollPhysics(),
                    itemCount: items.length,
                    onPageChanged: (i) => _onPageChanged(i, items),
                    itemBuilder: (_, i) {
                      final slot = _slot(i);
                      final controller = _slotShort[slot] == items[i].key ? (_controllers?[slot]) : null;
                      return _ShortView(
                        key: ValueKey(items[i].key),
                        short: items[i],
                        controller: controller,
                        paused: i == _index && _paused,
                        revealTick: _revealTick,
                        fullscreen: _fullscreen,
                        onTap: _togglePause,
                        onFullVideo: () => _openFullVideo(items[i]),
                      );
                    },
                  ),
                  )
                else
                  // Centered on the screen; a plain Stack child sits top left.
                  Positioned.fill(
                    child: Center(
                      child: SingleChildScrollView(
                        child: feed.error != null
                            ? ErrorView(error: feed.error!, onRetry: () => ref.read(_feed.notifier).refresh())
                            : feed.isLoading
                                ? const LoadingView()
                                : EmptyView(
                                    message: context.l10n.shortsEmpty,
                                    hint: context.l10n.shortsEmptyHint,
                                    icon: Icons.slow_motion_video,
                                  ),
                      ),
                    ),
                  ),
                _TopBar(
                  title: widget.source.title,
                  mode: widget.source.isFeed ? ref.watch(shortsModeProvider) : null,
                  onMode: (mode) {
                    Haptics.selection();
                    ref.read(shortsModeProvider.notifier).set(mode);
                  },
                  fullscreen: _fullscreen,
                  onToggleFullscreen: _toggleFullscreen,
                  // Shuffle and settings only while paused, and when there
                  // is nothing to play (the settings may be why).
                  showAll: _paused || items.isEmpty || MediaQuery.accessibleNavigationOf(context),
                  showTitle: _titleShown || _paused || items.isEmpty || MediaQuery.accessibleNavigationOf(context),
                  muted: _muted,
                  onToggleMute: _toggleMute,
                  onRefresh: () => ref.read(_feed.notifier).refresh(),
                  // A markers grid's shorts keep its order and filters.
                  adjustable: widget.source.markers == null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    this.title,
    this.mode,
    this.onMode,
    required this.fullscreen,
    required this.onToggleFullscreen,
    required this.muted,
    required this.onToggleMute,
    required this.onRefresh,
    this.adjustable = true,
    this.showAll = true,
    this.showTitle = true,
  });

  /// Whether the shorts/loops switch or the title shows; it fades out while
  /// a short plays.
  final bool showTitle;

  /// Whether the less used buttons show too; while a short plays only
  /// fullscreen and mute stay.
  final bool showAll;

  /// Whether shuffle and the shorts settings apply.
  final bool adjustable;

  /// E.g. the performer whose shorts these are.
  final String? title;

  /// The shorts tab's shorts/loops switch, in place of a title; null
  /// elsewhere (a channel's shorts, a markers grid's loops).
  final ShortsMode? mode;
  final ValueChanged<ShortsMode>? onMode;
  final bool fullscreen;
  final VoidCallback onToggleFullscreen;
  final bool muted;
  final VoidCallback onToggleMute;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // In fullscreen only a faint button to leave it again.
    if (fullscreen) {
      return SafeArea(
        child: Align(
          alignment: Alignment.topRight,
          child: Opacity(
            opacity: 0.6,
            child: IconButton(
              tooltip: l.exitFullscreen,
              color: Colors.white,
              icon: const Icon(Icons.fullscreen_exit, shadows: _shadow),
              onPressed: onToggleFullscreen,
            ),
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.of(context).videoScrimSoft, Colors.transparent],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (Navigator.of(context).canPop()) const BackButton(color: Colors.white) else const SizedBox(width: AppSpacing.l),
            Expanded(
              child: _Fade(
                shown: showTitle,
                child: mode != null
                  ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      // Only as tall as the switch, not the screen.
                      heightFactor: 1,
                      child: _ModeSwitch(mode: mode!, onMode: onMode!),
                    )
                  : title == null
                  ? const SizedBox.shrink()
                  : Text(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, shadows: _shadow),
                    ),
              ),
            ),
            IconButton(
              tooltip: l.fullscreen,
              color: Colors.white,
              icon: const Icon(Icons.fullscreen),
              onPressed: onToggleFullscreen,
            ),
            IconButton(
              tooltip: muted ? l.unmute : l.mute,
              color: Colors.white,
              icon: Icon(muted ? Icons.volume_off : Icons.volume_up),
              onPressed: onToggleMute,
            ),
            if (adjustable)
              _WhenPaused(
                shown: showAll,
                axis: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: l.sortShuffle,
                      color: Colors.white,
                      icon: const Icon(Icons.shuffle),
                      onPressed: onRefresh,
                    ),
                    IconButton(
                      tooltip: l.shortsSettings,
                      color: Colors.white,
                      icon: const Icon(Icons.tune),
                      onPressed: () => showShortsSettingsSheet(context),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// A small blur: the overlay is drawn anew with every video frame, and a
// wide blur behind every label and icon cost raster time.
/// "Shorts | Loops" at the top of the shorts tab, like TikTok's feeds:
/// the chosen one bold and underlined.
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.onMode});

  final ShortsMode mode;
  final ValueChanged<ShortsMode> onMode;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, shadows: _shadow);
    return Semantics(
      label: l.shortsModeSemantics,
      container: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final m in ShortsMode.values)
              Semantics(
                selected: m == mode,
                button: true,
                child: InkWell(
                  borderRadius: AppRadius.badgeBorder,
                  onTap: m == mode ? null : () => onMode(m),
                  child: ConstrainedBox(
                    // A 48 dp target.
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
                      child: Column(
                        // Only as tall as the label: in the bar's row a full
                        // height column pulled the whole bar to the middle.
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            m.label(l),
                            style: style?.copyWith(
                              fontWeight: m == mode ? FontWeight.w700 : FontWeight.w400,
                              color: m == mode ? Colors.white : Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 2),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 2,
                            width: m == mode ? 20 : 0,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

const _shadow = [Shadow(offset: Offset(0, 1), blurRadius: 2, color: Colors.black54)];

/// One page: the video (or its screenshot until it is loaded), the info at
/// the bottom, the actions on the right and a progress bar.
class _ShortView extends ConsumerStatefulWidget {
  const _ShortView({
    super.key,
    required this.short,
    required this.controller,
    required this.paused,
    this.revealTick = 0,
    required this.fullscreen,
    required this.onTap,
    required this.onFullVideo,
  });

  /// Changes with every swipe: the info shows again.
  final int revealTick;

  final Short short;
  final VideoController? controller;
  final bool paused;

  /// Hides everything but the video and the seek bar.
  final bool fullscreen;
  final VoidCallback onTap;
  final VoidCallback onFullVideo;

  @override
  ConsumerState<_ShortView> createState() => _ShortViewState();
}

class _ShortViewState extends ConsumerState<_ShortView> {
  bool _rating = false;
  bool _fast = false;

  /// In fullscreen the seek bar shows for a few seconds (on entering it, on
  /// a new short, on a tap) and then hides, unless it is being scrubbed.
  static const _barTimeout = Duration(seconds: 3);
  bool _barShown = true;
  bool _scrubbing = false;
  Timer? _barTimer;

  /// The info at the bottom left shows for [kShortsInfoTimeout] after a
  /// swipe, then fades out until the short is paused.
  bool _infoShown = true;
  Timer? _infoTimer;

  @override
  void initState() {
    super.initState();
    _showBar();
    _showInfo();
  }

  void _showInfo() {
    _infoTimer?.cancel();
    if (!_infoShown && mounted) setState(() => _infoShown = true);
    _infoShown = true;
    _infoTimer = Timer(kShortsInfoTimeout, () {
      if (mounted) setState(() => _infoShown = false);
    });
  }

  @override
  void didUpdateWidget(_ShortView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fullscreen != widget.fullscreen) _showBar();
    // Playing on after a pause: the info goes again a moment later.
    if (oldWidget.revealTick != widget.revealTick || (oldWidget.paused && !widget.paused)) _showInfo();
    // The pool's player moved on to another short: don't leave it at 2×.
    if (_fast && oldWidget.controller != widget.controller) {
      oldWidget.controller?.player.setRate(1);
      _fast = false;
    }
  }

  @override
  void dispose() {
    _barTimer?.cancel();
    _infoTimer?.cancel();
    // Swiped away while holding: the release never arrives here.
    if (_fast) _player?.setRate(1);
    super.dispose();
  }

  void _showBar() {
    _barTimer?.cancel();
    if (!_barShown && mounted) setState(() => _barShown = true);
    _barShown = true;
    if (!widget.fullscreen || _scrubbing) return;
    _barTimer = Timer(_barTimeout, () {
      if (mounted && !_scrubbing) setState(() => _barShown = false);
    });
  }

  Player? get _player => widget.controller?.player;

  void _setFast(bool fast) {
    final player = _player;
    // A paused short stays paused while held.
    if (player == null || fast == _fast || (fast && widget.paused)) return;
    if (fast) Haptics.light();
    player.setRate(fast ? 2 : 1);
    setState(() => _fast = fast);
  }

  void _showError(Object e) {
    final l = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.saveFailed(errorText(l, e)))));
  }

  void _rate(int stars) {
    Haptics.selection();
    final current = effectiveStars(ref, widget.short.scene);
    // Tapping the current rating again removes it.
    ref.read(sceneEditsProvider.notifier).rate(widget.short.scene, stars == current ? 0 : stars).catchError(_showError);
    setState(() => _rating = false);
  }

  Future<void> _addO() async {
    Haptics.medium();
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(sceneEditsProvider.notifier);
    try {
      final count = await notifier.addO(widget.short.scene);
      messenger.showSnackBar(SnackBar(
        content: Text(l.oCountValue(count)),
        // With an action, snack bars would stay until tapped.
        persist: false,
        action: SnackBarAction(label: l.undo, onPressed: () => notifier.removeO(widget.short.scene).catchError(_showError)),
      ));
    } catch (e) {
      if (mounted) _showError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final short = widget.short;
    final scene = short.scene;
    final marker = short.marker;
    // Fill the screen when that crops little (a portrait video on a phone);
    // else show it whole (wide videos, any video on a landscape tablet).
    final screen = MediaQuery.sizeOf(context);
    final fit = Short.fitFor(short.aspect, screen.height <= 0 ? 1 : screen.width / screen.height);
    final saved = ref.watch(watchLaterProvider.select((ids) => ids.contains(scene.id)));
    final stars = effectiveStars(ref, scene);
    final oCount = effectiveOCounter(ref, scene);
    // A marker's own tag first.
    final tags = [
      if (marker != null) marker.tag,
      ...effectiveTags(ref, scene).where((t) => t.id != marker?.tag.id),
    ];
    final screenshot = marker?.screenshotUrl ?? scene.screenshotUrl;
    final performer = scene.performers.firstOrNull;
    final studio = scene.studio;
    final controller = widget.controller;
    // Above the home indicator when the navigation bar is hidden.
    final bottom = MediaQuery.paddingOf(context).bottom;
    final showBar = !widget.fullscreen || _barShown;
    // While the short plays only its main actions stay, so they cover
    // less of the video; pausing shows the rest. Screen readers get all.
    final showAll = widget.paused || MediaQuery.accessibleNavigationOf(context);
    final showInfo = showAll || _infoShown;
    // A gallery's clip: no scene to rate, count, save or open.
    final sceneActions = !short.isImage;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (screenshot != null) StashImage(screenshot, fit: fit),
        if (controller != null)
          Video(controller: controller, fit: fit, fill: Colors.transparent, controls: _noControls),
        // Hold for double speed, like TikTok.
        HoldDetector(
          onHoldStart: () => _setFast(true),
          onHoldEnd: () => _setFast(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (_rating) {
                setState(() => _rating = false);
              } else {
                widget.onTap();
                _showBar();
              }
            },
            child: Center(child: _CenterIndicator(player: _player, paused: widget.paused)),
          ),
        ),
        if (_fast)
          Positioned(
            top: MediaQuery.paddingOf(context).top + 56,
            left: 0,
            right: 0,
            child: Center(child: _Pill(child: Text(l.fastForward2x, style: const TextStyle(color: Colors.white)))),
          ),
        if (!widget.fullscreen) ...[
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 260,
            child: IgnorePointer(
              child: _Fade(
                shown: showInfo,
                child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [AppColors.of(context).videoScrim, Colors.transparent],
                  ),
                ),
              ),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.l,
            right: 88,
            bottom: bottom + AppSpacing.xxl,
            child: _Fade(
              shown: showInfo,
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    if (studio != null)
                      _Link(
                        text: studio.name,
                        bold: true,
                        onTap: () => openStudio(ref, studio.id),
                      ),
                    for (final p in scene.performers)
                      _Link(text: '@${p.name}', bold: true, onTap: () => openPerformer(ref, p.id)),
                  ],
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(children: [
                    if (marker != null)
                      const WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(Icons.bookmark, color: Colors.white, size: 16, shadows: _shadow),
                        ),
                      ),
                    TextSpan(text: short.title),
                  ]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: AppTextSize.overlayTitle, shadows: _shadow),
                ),
                // A marker's scene, which "full video" opens.
                if (marker != null)
                  Text(
                    scene.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 13, shadows: _shadow),
                  ),
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final t in tags.take(5)) _Link(text: '#${t.name}', onTap: () => openTag(ref, t.id)),
                    ],
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  [
                    if (sceneActions) l.playsCount(scene.playCount),
                    // A ranged marker with its place in the scene.
                    if (marker?.endSeconds case final end?)
                      markerTimeLabel(l, marker!.seconds, end, withLength: true)
                    else if (short.duration > 0)
                      formatDuration(short.duration),
                  ].join(' \u2022 '),
                  style: const TextStyle(color: Colors.white70, fontSize: AppTextSize.overlayLabel, shadows: _shadow),
                ),
              ],
            ),
            ),
          ),
          Positioned(
            right: 4,
            bottom: bottom + 28,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (performer != null)
                  _Action(
                    label: performer.name,
                    onTap: () => openPerformer(ref, performer.id),
                    child: DecoratedBox(
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                      child: ChannelAvatar(name: performer.name, imageUrl: performer.imageUrl, radius: 22),
                    ),
                  ),
                if (sceneActions) ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 150),
                      child: _rating ? _StarPicker(stars: stars, onRate: _rate) : const SizedBox.shrink(),
                    ),
                    _Action(
                      label: stars == 0 ? l.shortsRate : '$stars',
                      onTap: () => setState(() => _rating = !_rating),
                      child: Icon(
                        stars == 0 ? Icons.star_outline_rounded : Icons.star_rounded,
                        // Over the video: the dark mode's rating color.
                        color: stars == 0 ? Colors.white : AppColors.forBrightness(Brightness.dark).rating,
                        size: 36,
                        shadows: _shadow,
                      ),
                    ),
                  ],
                ),
                _Action(
                  label: '$oCount',
                  tooltip: l.addO,
                  onTap: _addO,
                  child: const Icon(Icons.water_drop_outlined, color: Colors.white, size: 32, shadows: _shadow),
                ),
                _WhenPaused(
                  shown: showAll,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Action(
                        label: l.tabWatchLater,
                        onTap: () => ref.read(watchLaterProvider.notifier).toggle(scene.id),
                        child: Icon(
                          saved ? Icons.watch_later : Icons.watch_later_outlined,
                          color: Colors.white,
                          size: 32,
                          shadows: _shadow,
                        ),
                      ),
                      _Action(
                        label: l.shortsFullVideo,
                        onTap: widget.onFullVideo,
                        child: const Icon(Icons.open_in_full, color: Colors.white, size: 30, shadows: _shadow),
                      ),
                      _Action(
                        label: l.moreActions,
                        onTap: () => showSceneMenu(context, ref, scene),
                        child: const Icon(Icons.more_horiz, color: Colors.white, size: 30, shadows: _shadow),
                      ),
                    ],
                  ),
                ),
                ],
              ],
            ),
          ),
        ],
        if (controller != null)
          Positioned(
            left: AppSpacing.s,
            right: AppSpacing.s,
            bottom: bottom,
            // The player's seek bar: sprite thumbnails and marker dots, loaded
            // once touched. In fullscreen it hides after a few seconds; a tap
            // where it was brings it back without seeking.
            child: Stack(
              children: [
                IgnorePointer(
                  ignoring: !showBar,
                  child: AnimatedOpacity(
                    opacity: showBar ? 1 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: PreviewSeekBar(
                      sceneId: short.isImage ? null : scene.id,
                      player: controller.player,
                      // A marker's bar covers only its clip.
                      window: short.isMarker ? (start: short.start!, end: short.end!) : null,
                      // The player knows only the clip: its 0 is the window's start.
                      windowRelative: true,
                      visible: false,
                      onInteractionStart: () {
                        _scrubbing = true;
                        _barTimer?.cancel();
                      },
                      onInteractionEnd: () {
                        _scrubbing = false;
                        _showBar();
                      },
                    ),
                  ),
                ),
                if (!showBar)
                  Positioned.fill(
                    child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _showBar),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

Widget _noControls(VideoState state) => const SizedBox.shrink();

/// Fades [child] out while not [shown]; hidden, it takes no taps.
class _Fade extends StatelessWidget {
  const _Fade({required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        ignoring: !shown,
        child: AnimatedOpacity(
          opacity: shown ? 1 : 0,
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 400),
          curve: Curves.easeOut,
          child: child,
        ),
      );
}

/// Slides and fades [child] in while [shown], e.g. the actions a playing
/// short hides.
class _WhenPaused extends StatelessWidget {
  const _WhenPaused({required this.shown, required this.child, this.axis = Axis.vertical});

  final bool shown;
  final Axis axis;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          // Only as large as the child across: a full height Align would
          // pull the top bar to the middle of the screen.
          child: SizeTransition(sizeFactor: animation, axis: axis, fixedCrossAxisSizeFactor: 1, child: child),
        ),
        child: shown ? KeyedSubtree(key: const ValueKey(true), child: child) : const SizedBox.shrink(),
      );
}

/// Play icon while paused, a spinner while the video buffers.
class _CenterIndicator extends StatelessWidget {
  const _CenterIndicator({required this.player, required this.paused});

  final Player? player;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final player = this.player;
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedOpacity(
          opacity: paused ? 1 : 0,
          duration: const Duration(milliseconds: 150),
          child: const Icon(Icons.play_arrow_rounded, size: 88, color: Colors.white70),
        ),
        if (player != null && !paused)
          StreamBuilder<bool>(
            stream: player.stream.buffering,
            initialData: player.state.buffering,
            builder: (_, snapshot) => snapshot.data!
                ? const SizedBox.square(
                    dimension: 40,
                    child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white70),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }
}

/// Five stars in a pill, left of the rating button.
class _StarPicker extends StatelessWidget {
  const _StarPicker({required this.stars, required this.onRate});

  final int stars;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: _Pill(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                tooltip: i == stars ? l.removeRating : l.rateStars(i),
                icon: Icon(
                  i <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: i <= stars ? AppColors.forBrightness(Brightness.dark).rating : Colors.white,
                ),
                onPressed: () => onRate(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: AppColors.of(context).videoScrimSoft, borderRadius: AppRadius.pillBorder),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), child: child),
      );
}

class _Link extends StatelessWidget {
  const _Link({required this.text, required this.onTap, this.bold = false});

  final String text;
  final VoidCallback onTap;
  final bool bold;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Text(
          text,
          style: TextStyle(
            color: Colors.white,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            shadows: _shadow,
          ),
        ),
      );
}

class _Action extends StatelessWidget {
  const _Action({required this.label, required this.onTap, required this.child, this.tooltip});

  final String label;
  final VoidCallback onTap;
  final Widget child;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final action = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            child,
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: AppTextSize.overlayLabel,
                fontWeight: FontWeight.w600,
                shadows: _shadow,
              ),
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: tooltip == null ? action : Tooltip(message: tooltip, child: action),
    );
  }
}
