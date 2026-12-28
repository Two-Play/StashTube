import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/haptics.dart';
import '../../core/config/theme.dart';
import '../../core/utils/format.dart';
import '../../data/models/scene.dart';
import '../../data/providers.dart';
import '../../data/repositories/stash_repository.dart';
import '../../l10n/l10n.dart';
import '../../widgets/animated_previews.dart';
import '../../widgets/stash_image.dart';
import '../../widgets/status_views.dart';
import '../edit/edit_common.dart';
import '../pip/pip.dart' show playerPlayingProvider;
import '../player/player_providers.dart';
import '../player/scene_actions.dart' show showRatingSheet;
import '../player/scene_edits.dart';
import '../security/app_lock.dart';
import '../settings/scene_card_config.dart';
import '../settings/settings_button.dart' show settingsOpenProvider;
import '../tags/tag_editor.dart';
import 'cleanup_preview.dart';
import 'cleanup_providers.dart';
import 'cleanup_review_page.dart';

/// The clean-up stack (19.2): the scenes not marked organized, one card at a
/// time. A swipe skips; rate, tag and organize a scene, or mark it for
/// deletion. Nothing is deleted before the list of marks is confirmed.
class CleanupPage extends ConsumerStatefulWidget {
  const CleanupPage({super.key});

  @override
  ConsumerState<CleanupPage> createState() => _CleanupPageState();
}

class _CleanupPageState extends ConsumerState<CleanupPage> {
  /// How many cards ahead of the end the next page loads.
  static const _loadAhead = 4;

  final _pages = PageController();
  int _index = 0;
  bool _busy = false;

  /// The card shown, to stay on it when cards before it are removed.
  String? _currentId;

  /// The preview: sound stays as chosen for the following cards; a pause
  /// and a start by hand hold for one card.
  bool _muted = true;
  bool _paused = false;
  String? _startedId;

  late final ValueNotifier<double> _miniplayerHeight;
  bool _mainExpanded = false;

  @override
  void initState() {
    super.initState();
    _miniplayerHeight = ref.read(miniplayerHeightProvider)..addListener(_onMiniplayerHeight);
    _mainExpanded = _miniplayerHeight.value > kMiniPlayerHeight + 1;
  }

  void _onMiniplayerHeight() {
    final expanded = _miniplayerHeight.value > kMiniPlayerHeight + 1;
    if (expanded != _mainExpanded) setState(() => _mainExpanded = expanded);
  }

  @override
  void dispose() {
    _miniplayerHeight.removeListener(_onMiniplayerHeight);
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    if (!_pages.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(page, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  void _onPageChanged(int page) {
    final scenes = ref.read(cleanupStackProvider).scenes;
    setState(() {
      _index = page;
      _paused = false;
      _startedId = null;
      _currentId = page < scenes.length ? scenes[page].id : null;
    });
    if (page >= scenes.length - _loadAhead) ref.read(cleanupStackProvider.notifier).loadMore();
  }

  /// Moves on from [scene], if it is still the card shown.
  void _advancePast(Scene scene) {
    final at = ref.read(cleanupStackProvider).scenes.indexWhere((s) => s.id == scene.id);
    if (at >= 0 && at == _index) _goTo(at + 1);
  }

  /// Keeps the shown card when the stack changes around it (deletions).
  void _keepCard(CleanupState state) {
    final id = _currentId;
    var at = id == null ? -1 : state.scenes.indexWhere((s) => s.id == id);
    if (at < 0) at = _index.clamp(0, state.scenes.length);
    _currentId = at < state.scenes.length ? state.scenes[at].id : null;
    if (at == _index) return;
    _index = at;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pages.hasClients) _pages.jumpToPage(at);
    });
  }

  void _showError(Object error) {
    if (!mounted) return;
    Haptics.error();
    final l = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.saveFailed(errorText(l, error)))));
  }

  /// The scene as the server has it now: the player's edit form may have
  /// changed it, and a picker must not start from old values.
  Future<Scene?> _fresh(Scene scene) async {
    try {
      final found = await ref.read(stashRepositoryProvider).findScenesByIds([scene.id]);
      if (!mounted) return null;
      final fresh = found.firstOrNull;
      if (fresh != null) {
        _share(ProviderScope.containerOf(context, listen: false), fresh);
        ref.read(cleanupStackProvider.notifier).replace(fresh);
      }
      return fresh;
    } catch (e) {
      _showError(e);
      return null;
    }
  }

  /// Puts a scene's new metadata everywhere it shows but the stack.
  static void _share(ProviderContainer container, Scene scene) {
    container.read(cleanupMarksProvider.notifier).replace(scene);
    container.read(sceneEditsProvider.notifier).forget(scene.id);
    container.read(nowPlayingProvider.notifier).replaceScene(scene);
  }

  Future<bool> _save(Scene scene, Map<String, dynamic> changes) async {
    // Read what's needed up front: the page may be gone once the server
    // answers.
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _busy = true);
    try {
      final updated = await container.read(stashRepositoryProvider).updateScene(scene.id, changes);
      container.invalidate(sceneListProvider);
      // Organized and to be deleted would contradict each other, even if
      // the page is gone by now.
      if (changes['organized'] == true) container.read(cleanupMarksProvider.notifier).unmark(scene.id);
      _share(container, updated);
      if (!mounted) return false;
      ref.read(cleanupStackProvider.notifier).replace(updated);
      return true;
    } catch (e) {
      _showError(e);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleOrganized(Scene scene) async {
    final organize = !scene.organized;
    if (!await _save(scene, {'organized': organize})) return;
    Haptics.medium();
    if (organize && mounted) _advancePast(scene);
  }

  void _toggleDelete(Scene scene) {
    final marks = ref.read(cleanupMarksProvider.notifier);
    if (marks.contains(scene.id)) {
      Haptics.light();
      marks.unmark(scene.id);
    } else {
      Haptics.medium();
      marks.mark(scene);
      _advancePast(scene);
    }
  }

  Future<void> _pickStudio(Scene scene) async {
    final current = await _fresh(scene);
    if (current == null || !mounted) return;
    final studio = await showStudioPicker(context);
    if (studio == null || !mounted) return;
    await _save(current, {'studio_id': studio.id});
  }

  Future<void> _pickPerformers(Scene scene) async {
    final current = await _fresh(scene);
    if (current == null || !mounted) return;
    final picked = await showPerformerPicker(context, current.performers);
    if (picked == null || !mounted) return;
    await _save(current, {
      'performer_ids': [for (final p in picked) p.id],
    });
  }

  Future<void> _editTags(Scene scene) async {
    final current = await _fresh(scene);
    if (current == null || !mounted) return;
    await showSceneTagEditor(context, current, current.tags);
    // The other lists show tags on their cards.
    if (mounted) ref.invalidate(sceneListProvider);
  }

  void _review() {
    Haptics.selection();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CleanupReviewPage()));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = ref.watch(cleanupStackProvider);
    final marks = ref.watch(cleanupMarksProvider);
    _keepCard(state);
    final scene = _index < state.scenes.length ? state.scenes[_index] : null;
    final marked = scene != null && marks.any((s) => s.id == scene.id);
    // Nothing plays behind another tab or page, the settings, the lock
    // screen or the open player (the preview itself stops in the
    // background).
    final nowPlaying = ref.watch(nowPlayingProvider);
    final visible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true) &&
        !ref.watch(settingsOpenProvider) &&
        !ref.watch(appLockedProvider) &&
        !(nowPlaying != null && _mainExpanded);
    // The miniplayer was started: the preview gives way.
    if (nowPlaying != null) {
      ref.listen(playerPlayingProvider, (_, next) {
        if (next.value == true && visible && !_paused) setState(() => _paused = true);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.cleanupTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (marks.isNotEmpty)
            IconButton(
              tooltip: l.cleanupReview(marks.length),
              onPressed: _review,
              // The tooltip says the count to screen readers.
              icon: ExcludeSemantics(
                child: Badge(label: Text('${marks.length}'), child: const Icon(Icons.delete_outline)),
              ),
            ),
        ],
      ),
      body: switch (state) {
        CleanupState(scenes: [], :final error?) => ErrorView(
          error: error,
          onRetry: () => ref.read(cleanupStackProvider.notifier).loadMore(),
        ),
        CleanupState(scenes: [], loading: true) => const Center(child: CircularProgressIndicator()),
        CleanupState(scenes: []) => _End(
          message: l.cleanupEmpty,
          hint: l.cleanupEmptyHint,
          marked: marks.length,
          onReview: _review,
        ),
        _ => PageView.builder(
          controller: _pages,
          onPageChanged: _onPageChanged,
          itemCount: state.scenes.length + 1,
          itemBuilder: (_, i) {
            if (i >= state.scenes.length) {
              if (state.error case final error?) {
                return ErrorView(error: error, onRetry: () => ref.read(cleanupStackProvider.notifier).loadMore());
              }
              if (!state.atEnd) return const Center(child: CircularProgressIndicator());
              return _End(message: l.cleanupDone, hint: l.cleanupDoneHint, marked: marks.length, onReview: _review);
            }
            final card = state.scenes[i];
            return _Card(
              key: ValueKey(card.id),
              scene: card,
              position: l.cleanupPosition(i + 1, state.total < state.scenes.length ? state.scenes.length : state.total),
              marked: marks.any((s) => s.id == card.id),
              current: i == _index,
              visible: visible,
              paused: _paused,
              muted: _muted,
              started: _startedId == card.id,
              busy: _busy,
              onStart: () => setState(() {
                _startedId = card.id;
                _paused = false;
              }),
              onTogglePause: () {
                Haptics.light();
                setState(() => _paused = !_paused);
              },
              onToggleMute: () {
                Haptics.selection();
                setState(() => _muted = !_muted);
              },
              onOpen: () => ref.read(nowPlayingProvider.notifier).play(card),
              onRate: () => showRatingSheet(context, scene: card, onError: _showError),
              onStudio: () => _pickStudio(card),
              onClearStudio: () => _save(card, {'studio_id': null}),
              onPerformers: () => _pickPerformers(card),
              onTags: () => _editTags(card),
            );
          },
        ),
      },
      bottomNavigationBar: scene == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.s, AppSpacing.xs, AppSpacing.s, AppSpacing.s),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Action(
                        icon: marked ? Icons.restore_from_trash_outlined : Icons.delete_outline,
                        label: marked ? l.cleanupKeep : l.delete,
                        color: Theme.of(context).colorScheme.error,
                        onPressed: _busy ? null : () => _toggleDelete(scene),
                      ),
                    ),
                    Expanded(
                      child: _Action(
                        icon: Icons.skip_next_outlined,
                        label: l.cleanupSkip,
                        onPressed: _busy ? null : () => _goTo(_index + 1),
                      ),
                    ),
                    Expanded(
                      child: _Action(
                        icon: scene.organized ? Icons.check_circle : Icons.check_circle_outline,
                        label: l.organized,
                        color: Theme.of(context).colorScheme.primary,
                        selected: scene.organized,
                        onPressed: _busy ? null : () => _toggleOrganized(scene),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// One button of the bar: an icon over its name.
class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onPressed, this.color, this.selected});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  /// For a toggle: whether it is on.
  final bool? selected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    toggled: selected,
    child: TextButton(
      style: TextButton.styleFrom(
        foregroundColor: color ?? Theme.of(context).colorScheme.onSurface,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.s),
      ),
      onPressed: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 30),
          const SizedBox(height: AppSpacing.xs),
          Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

/// What shows without a card: nothing to tidy, or through the stack.
class _End extends StatelessWidget {
  const _End({required this.message, required this.hint, required this.marked, required this.onReview});

  final String message;
  final String hint;
  final int marked;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: EmptyView(
        message: message,
        hint: hint,
        icon: Icons.task_alt,
        actionLabel: marked > 0 ? context.l10n.cleanupReview(marked) : null,
        actionIcon: Icons.delete_outline,
        onAction: onReview,
      ),
    ),
  );
}

class _Card extends ConsumerWidget {
  const _Card({
    super.key,
    required this.scene,
    required this.position,
    required this.marked,
    required this.current,
    required this.visible,
    required this.paused,
    required this.muted,
    required this.started,
    required this.busy,
    required this.onStart,
    required this.onTogglePause,
    required this.onToggleMute,
    required this.onOpen,
    required this.onRate,
    required this.onStudio,
    required this.onClearStudio,
    required this.onPerformers,
    required this.onTags,
  });

  final Scene scene;
  final String position;
  final bool marked;

  /// The card shown; only it has a player.
  final bool current;

  /// The page is on screen.
  final bool visible;
  final bool paused;
  final bool muted;

  /// Started by hand, for when previews don't start by themselves.
  final bool started;
  final bool busy;
  final VoidCallback onStart;
  final VoidCallback onTogglePause;
  final VoidCallback onToggleMute;
  final VoidCallback onOpen;
  final VoidCallback onRate;
  final VoidCallback onStudio;
  final VoidCallback onClearStudio;
  final VoidCallback onPerformers;
  final VoidCallback onTags;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final stars = effectiveStars(ref, scene);
    final tags = effectiveTags(ref, scene);
    final meta = [
      if (scene.duration > 0) formatDuration(scene.duration),
      if (scene.displayDate case final date?) formatDate(date),
      if (scene.width != null && scene.height != null) '${scene.width}\u00d7${scene.height}',
    ].join(' \u00b7 ');

    Widget field(IconData icon, String label, String? value, VoidCallback onTap, {Widget? trailing}) => ListTile(
      enabled: !busy,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value == null || value.isEmpty ? '\u2014' : value, maxLines: 3, overflow: TextOverflow.ellipsis),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    );

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Media(
                scene: scene,
                current: current,
                visible: visible,
                paused: paused,
                muted: muted,
                started: started,
                onStart: onStart,
                onTogglePause: onTogglePause,
                onToggleMute: onToggleMute,
                onOpen: onOpen,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.l, AppSpacing.m, AppSpacing.l, AppSpacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (marked || scene.organized)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s),
                        child: Chip(
                          avatar: Icon(
                            marked ? Icons.delete_outline : Icons.check_circle,
                            size: 18,
                            color: marked ? colors.error : colors.primary,
                          ),
                          label: Text(marked ? l.cleanupMarked : l.organized),
                        ),
                      ),
                    Text(scene.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      [position, if (meta.isNotEmpty) meta].join(' \u00b7 '),
                      style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              field(
                stars > 0 ? Icons.star_rounded : Icons.star_border_rounded,
                l.cleanupRating,
                stars > 0 ? '\u2605' * stars : null,
                onRate,
              ),
              field(
                Icons.subscriptions_outlined,
                l.fieldStudio,
                scene.studio?.name,
                onStudio,
                trailing: scene.studio == null
                    ? null
                    : IconButton(
                        tooltip: l.clearField,
                        icon: const Icon(Icons.clear),
                        onPressed: busy ? null : onClearStudio,
                      ),
              ),
              field(
                Icons.people_outline,
                l.fieldPerformers,
                scene.performers.map((p) => p.name).join(', '),
                onPerformers,
              ),
              field(Icons.sell_outlined, l.tagsTitle, tags.map((t) => '#${t.name}').join(' '), onTags),
              const SizedBox(height: AppSpacing.l),
            ],
          ),
        ),
      ),
    );
  }
}

/// The still, with the scene playing over it on the card shown (by the
/// lists' preview settings, else on a tap).
class _Media extends ConsumerWidget {
  const _Media({
    required this.scene,
    required this.current,
    required this.visible,
    required this.paused,
    required this.muted,
    required this.started,
    required this.onStart,
    required this.onTogglePause,
    required this.onToggleMute,
    required this.onOpen,
  });

  final Scene scene;
  final bool current;
  final bool visible;
  final bool paused;
  final bool muted;
  final bool started;
  final VoidCallback onStart;
  final VoidCallback onTogglePause;
  final VoidCallback onToggleMute;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final fit = thumbnailFit(ref, scene.aspect, 16 / 9);
    final playable = scene.streamUrl != null;
    final wanted = previewsPlay(context, ref, feedPreviewsProvider) || started;
    final preview = current && playable && wanted;
    final buttonStyle = IconButton.styleFrom(
      backgroundColor: AppColors.of(context).videoScrimSoft,
      foregroundColor: Colors.white,
    );
    Widget still = StashImage(scene.screenshotUrl, fit: fit, fallbackIcon: Icons.movie_outlined);
    if (preview) {
      still = Semantics(
        button: true,
        label: paused ? l.play : l.pause,
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTogglePause, child: still),
      );
    }
    return ConstrainedBox(
      // Not most of a landscape screen.
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.45),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              still,
              if (preview)
                CleanupPreview(
                  key: ValueKey(scene.streamUrl),
                  scene: scene,
                  playing: visible && !paused,
                  muted: muted,
                  fit: fit,
                ),
              if (current && playable && (!wanted || paused))
                Center(
                  child: IconButton(
                    style: buttonStyle,
                    iconSize: 40,
                    tooltip: l.play,
                    icon: const Icon(Icons.play_arrow_rounded),
                    onPressed: wanted ? onTogglePause : onStart,
                  ),
                ),
              if (current && playable)
                Positioned(
                  top: AppSpacing.xs,
                  right: AppSpacing.xs,
                  child: Row(
                    children: [
                      if (preview)
                        IconButton(
                          style: buttonStyle,
                          tooltip: muted ? l.unmute : l.mute,
                          icon: Icon(muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
                          onPressed: onToggleMute,
                        ),
                      IconButton(
                        style: buttonStyle,
                        tooltip: l.cleanupOpenInPlayer,
                        icon: const Icon(Icons.open_in_full_rounded),
                        onPressed: onOpen,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
