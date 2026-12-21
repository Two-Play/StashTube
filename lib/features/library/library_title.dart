import 'package:flutter/widgets.dart';

/// Gives the pages the library shows ([LibraryPage]) its section menu as
/// their app bar's title: each page keeps its own app bar (search, server
/// avatar, its create button), only the title becomes the menu.
class LibraryTitleScope extends InheritedWidget {
  const LibraryTitleScope({super.key, required this.title, required super.child});

  final Widget title;

  /// The library's menu when the page is shown in the library, else
  /// [fallback] (the page's own title, as a tab or opened on its own).
  static Widget titleOr(BuildContext context, Widget fallback) =>
      context.dependOnInheritedWidgetOfExactType<LibraryTitleScope>()?.title ?? fallback;

  @override
  bool updateShouldNotify(LibraryTitleScope old) => old.title != title;
}
