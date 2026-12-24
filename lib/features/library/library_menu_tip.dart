import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/server_config.dart';
import '../../core/config/theme.dart';
import '../../l10n/l10n.dart';

/// Whether the one-time tip on the library's title menu was shown (stored
/// for all servers).
class LibraryMenuTipSeenNotifier extends Notifier<bool> {
  static const _key = 'library_menu_tip_seen';

  @override
  bool build() {
    try {
      return ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;
    } catch (_) {
      // No preferences (bare tests): nothing to show.
      return true;
    }
  }

  Future<void> markSeen() async {
    state = true;
    await ref.read(sharedPreferencesProvider).setBool(_key, true);
  }
}

final libraryMenuTipSeenProvider = NotifierProvider<LibraryMenuTipSeenNotifier, bool>(LibraryMenuTipSeenNotifier.new);

/// Shows the tip over the whole app: the screen dims except a spotlight on
/// [target] (the library's title, in global coordinates), with a short
/// explanation beside it. True when the user tapped the spotlight, so the
/// caller opens the menu; false or null when the tip was just dismissed.
Future<bool?> showLibraryMenuTip(BuildContext context, Rect target) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<bool>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    transitionDuration: reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
    pageBuilder: (context, _, _) => LibraryMenuTip(target: target),
    transitionBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut), child: child),
  );
}

/// The coach mark of [showLibraryMenuTip]: a scrim with a rounded hole over
/// [target] and a bubble below it. A tap on the hole pops true; a tap
/// elsewhere or the button pops false.
class LibraryMenuTip extends StatelessWidget {
  const LibraryMenuTip({super.key, required this.target});

  final Rect target;

  static const _padding = 6.0;
  static const _maxBubbleWidth = 340.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hole = target.inflate(_padding);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 2 * AppSpacing.l).clamp(0.0, _maxBubbleWidth);
        final left = hole.left.clamp(AppSpacing.l, constraints.maxWidth - AppSpacing.l - width);
        return Stack(
          children: [
            // Taps outside the spotlight dismiss the tip.
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pop(false),
                child: ExcludeSemantics(
                  child: CustomPaint(painter: _SpotlightPainter(hole: hole, color: Colors.black.withValues(alpha: 0.72))),
                ),
              ),
            ),
            Positioned.fromRect(
              rect: hole,
              child: Semantics(
                button: true,
                label: l.librarySectionMenu,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(true),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                      border: Border.all(color: scheme.primary, width: 2),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: left,
              top: hole.bottom + AppSpacing.m,
              width: width,
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                explicitChildNodes: true,
                label: l.libraryMenuTipTitle,
                child: Material(
                  color: scheme.surfaceContainerHigh,
                  elevation: 6,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.l, AppSpacing.l, AppSpacing.l, AppSpacing.s),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.touch_app_outlined, color: scheme.primary),
                            const SizedBox(width: AppSpacing.s),
                            Expanded(child: Text(l.libraryMenuTipTitle, style: theme.textTheme.titleMedium)),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s),
                        Text(l.libraryMenuTipBody, style: theme.textTheme.bodyMedium),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            autofocus: true,
                            onPressed: () => Navigator.of(context).pop(false),
                            child: Text(l.gestureTipsDone),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter({required this.hole, required this.color});

  final Rect hole;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(RRect.fromRectAndRadius(hole, const Radius.circular(AppRadius.chip))),
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) => old.hole != hole || old.color != color;
}
