import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/theme.dart';
import '../../data/models/list_queries.dart';
import '../../data/models/tag.dart';
import '../../data/providers.dart';
import '../../widgets/chip_bar.dart';
import '../../widgets/paged_sliver.dart';
import '../../widgets/stash_image.dart';
import '../library/library_title.dart';
import '../shell/navigation.dart';
import 'tag_editor.dart';
import '../../l10n/l10n.dart';
import '../auth/server_avatar.dart';

/// Discover: every tag that has scenes, most used first (8.2).
class TagsPage extends ConsumerStatefulWidget {
  const TagsPage({super.key});

  @override
  ConsumerState<TagsPage> createState() => _TagsPageState();
}

class _TagsPageState extends ConsumerState<TagsPage> {
  var _query = const TagQuery();

  @override
  Widget build(BuildContext context) {
    final provider = tagListProvider(_query);
    return Scaffold(
      appBar: AppBar(
        title: LibraryTitleScope.titleOr(context, Text(context.l10n.tagsTitle)),
        actions: const [ServerAvatarButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(context.l10n.newTag),
        onPressed: () async {
          final tag = await showCreateTagDialog(context, ref);
          if (tag != null) openTag(ref, tag.id);
        },
      ),
      body: RefreshIndicator(
        onRefresh: () => refreshFuture(ref, provider.future),
        child: LoadMoreListener(
          onLoadMore: () => ref.read(provider.notifier).loadMore(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              PinnedBar(
                child: ChipBar<TagSort>(
                  values: TagSort.values,
                  selected: _query.sort,
                  labelOf: (s) => s.label(context.l10n),
                  onSelected: (s) => setState(() => _query = TagQuery(sort: s)),
                ),
              ),
              PagedSliver<Tag>(
                value: ref.watch(provider),
                emptyMessage: context.l10n.tagsEmpty,
                emptyIcon: Icons.sell_outlined,
                emptyHint: context.l10n.tagsEmptyHint,
                padding: const EdgeInsets.all(12),
                gridDelegate: tagGridDelegate(context),
                onRetry: () => ref.invalidate(provider),
                onLoadMore: () => ref.read(provider.notifier).loadMore(retry: true),
                onGoToPage: (page) => ref.read(provider.notifier).goToPage(page),
                itemBuilder: (_, tag) => TagTile(tag: tag),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tag tiles keep their 1.6 shape, but grow taller with large text, which
/// would otherwise overflow them.
SliverGridDelegate tagGridDelegate(BuildContext context) {
  final textScaler = MediaQuery.textScalerOf(context);
  final grows = textScaler.scale(1) > 1.1;
  return SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 200,
    childAspectRatio: 1.6,
    // Padding, two title lines and the count line.
    mainAxisExtent: grows ? 20 + textScaler.scale(2 * 24 + 18) : null,
    mainAxisSpacing: 8,
    crossAxisSpacing: 8,
  );
}

/// Tag card: image (or the accent color) with the name and scene count.
class TagTile extends ConsumerWidget {
  const TagTile({super.key, required this.tag});

  final Tag tag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      label: '${tag.name}, ${context.l10n.scenesCount(tag.sceneCount)}',
      excludeSemantics: true,
      onTap: () => openTag(ref, tag.id),
      child: Material(
        color: colors.primaryContainer,
        borderRadius: AppRadius.cardBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openTag(ref, tag.id),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (tag.imageUrl != null)
                Opacity(opacity: 0.55, child: StashImage(tag.imageUrl, fallbackIcon: Icons.sell_outlined)),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Gives way to the count when the tile gets too short.
                    Flexible(
                      child: Text(
                        '#${tag.name}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(color: colors.onPrimaryContainer, fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      context.l10n.scenesCount(tag.sceneCount),
                      style: theme.textTheme.bodySmall?.copyWith(color: colors.onPrimaryContainer),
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
