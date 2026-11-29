import 'package:flutter/material.dart';

import '../core/config/haptics.dart';
import '../data/models/scene.dart';
import '../l10n/l10n.dart';

/// The scenes picked in a list for a change to all of them (bulk edit):
/// a long press on a tile starts it, then taps add and remove scenes.
class SceneSelection extends ChangeNotifier {
  final _scenes = <String, Scene>{};

  bool get active => _scenes.isNotEmpty;
  int get length => _scenes.length;
  List<Scene> get scenes => List.unmodifiable(_scenes.values);

  bool contains(String id) => _scenes.containsKey(id);

  void toggle(Scene scene) {
    if (_scenes.remove(scene.id) == null) _scenes[scene.id] = scene;
    notifyListeners();
  }

  void addAll(Iterable<Scene> scenes) {
    for (final s in scenes) {
      _scenes[s.id] = s;
    }
    notifyListeners();
  }

  void clear() {
    if (_scenes.isEmpty) return;
    _scenes.clear();
    notifyListeners();
  }
}

/// Gives the tiles below their list's [SceneSelection]; lists without one
/// (shelves, "Up next") don't select.
class SceneSelectionScope extends InheritedNotifier<SceneSelection> {
  const SceneSelectionScope({super.key, required SceneSelection selection, required super.child})
    : super(notifier: selection);

  /// The selection, rebuilding [context] when it changes.
  static SceneSelection? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SceneSelectionScope>()?.notifier;

  /// The selection, without rebuilding (for callbacks).
  static SceneSelection? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SceneSelectionScope>()?.notifier;
}

/// What a tile does with the selection: while one is active, a tap picks
/// the scene; a long press starts one.
class SceneTileSelection {
  SceneTileSelection.of(BuildContext context, this.scene) : selection = SceneSelectionScope.of(context);

  final Scene scene;
  final SceneSelection? selection;

  bool get selecting => selection?.active ?? false;
  bool get selected => selection?.contains(scene.id) ?? false;

  /// The tap: [play] unless selecting.
  VoidCallback tap(VoidCallback play) => selecting
      ? () {
          Haptics.selection();
          selection!.toggle(scene);
        }
      : play;

  /// The long press: picks the scene, or [otherwise] without a selection.
  VoidCallback? longPress([VoidCallback? otherwise]) => selection == null
      ? otherwise
      : () {
          Haptics.heavy();
          selection!.toggle(scene);
        };

  /// The thumbnail with a check mark while selecting.
  Widget thumbnail(BuildContext context, Widget child) =>
      selecting ? SelectedThumbnail(selected: selected, child: child) : child;

  /// How a screen reader hears the tile while selecting.
  String label(BuildContext context, String label) {
    if (!selecting) return label;
    final l = context.l10n;
    return '${selected ? l.selected : l.notSelected}, $label';
  }
}

/// A thumbnail while its list selects: a round check box at the top left,
/// the picture dimmed and inset when picked.
class SelectedThumbnail extends StatelessWidget {
  const SelectedThumbnail({super.key, required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 150);
    return Stack(
      children: [
        AnimatedScale(
          scale: selected ? 0.92 : 1,
          duration: duration,
          child: AnimatedOpacity(opacity: selected ? 0.7 : 1, duration: duration, child: child),
        ),
        Positioned(
          left: 8,
          top: 8,
          child: AnimatedContainer(
            duration: duration,
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? scheme.primary : Colors.black45,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: selected ? Icon(Icons.check, size: 16, color: scheme.onPrimary) : null,
          ),
        ),
      ],
    );
  }
}
