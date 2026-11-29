import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// A button of [showTextInputDialog]: [label], answering [value]; the last
/// one is the filled (main) button, which Enter also presses.
typedef TextDialogAction<T> = ({String label, T value});

/// Asks for a line of text (a name, a title): [title], a field labelled
/// [label] filled with [initialText], Cancel and [actions]. Resolves to the
/// trimmed text and the pressed action's value, or null when cancelled;
/// empty text can't be confirmed. The dialog owns its text controller, so
/// it lives as long as the dialog (also through its closing animation).
Future<({String text, T value})?> showTextInputDialog<T>(
  BuildContext context, {
  required String title,
  required String label,
  String initialText = '',
  required List<TextDialogAction<T>> actions,
}) => showDialog<({String text, T value})>(
  context: context,
  useRootNavigator: true,
  builder: (_) => _TextInputDialog<T>(title: title, label: label, initialText: initialText, actions: actions),
);

class _TextInputDialog<T> extends StatefulWidget {
  const _TextInputDialog({required this.title, required this.label, required this.initialText, required this.actions});

  final String title;
  final String label;
  final String initialText;
  final List<TextDialogAction<T>> actions;

  @override
  State<_TextInputDialog<T>> createState() => _TextInputDialogState<T>();
}

class _TextInputDialogState<T> extends State<_TextInputDialog<T>> {
  late final _controller = TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done(T value) {
    final text = _controller.text.trim();
    if (text.isNotEmpty) Navigator.pop(context, (text: text, value: value));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: widget.label, border: const OutlineInputBorder()),
      onSubmitted: (_) => _done(widget.actions.last.value),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
      for (final (i, action) in widget.actions.indexed)
        i == widget.actions.length - 1
            ? FilledButton(onPressed: () => _done(action.value), child: Text(action.label))
            : TextButton(onPressed: () => _done(action.value), child: Text(action.label)),
    ],
  );
}
