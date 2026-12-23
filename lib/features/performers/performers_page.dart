import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/list_queries.dart';
import '../../data/models/performer.dart';
import '../../data/providers.dart';
import '../../widgets/chip_bar.dart';
import '../../widgets/paged_sliver.dart';
import '../../widgets/performer_tile.dart';
import '../search/search_page.dart';
import '../edit/create_dialog.dart';
import '../library/library_title.dart';
import '../shell/navigation.dart';
import '../../l10n/l10n.dart';
import '../auth/server_avatar.dart';

class PerformersPage extends ConsumerStatefulWidget {
  const PerformersPage({super.key, this.initialSort = PerformerSort.name});

  /// The sort chip selected at first; [PerformerSort.favorites] lists only
  /// the favorites.
  final PerformerSort initialSort;

  @override
  ConsumerState<PerformersPage> createState() => _PerformersPageState();
}

class _PerformersPageState extends ConsumerState<PerformersPage> {
  late var _query = PerformerQuery(sort: widget.initialSort);

  @override
  Widget build(BuildContext context) {
    final provider = performerListProvider(_query);

    return Scaffold(
      appBar: AppBar(
        title: LibraryTitleScope.titleOr(context, Text(context.l10n.performersTitle)),
        actions: [
          IconButton(
            tooltip: context.l10n.search,
            icon: const Icon(Icons.search),
            onPressed: () => openSearch(ref, scope: SearchScope.performers),
          ),
          const ServerAvatarButton(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: Text(context.l10n.newPerformer),
        onPressed: () async {
          final performer = await showCreateDialog(
            context,
            title: context.l10n.newPerformer,
            create: (name) => createPerformer(ref, name),
          );
          if (performer != null) openPerformer(ref, performer.id);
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
                child: ChipBar<PerformerSort>(
                  values: PerformerSort.values,
                  selected: _query.sort,
                  labelOf: (s) => s.label(context.l10n),
                  onSelected: (s) => setState(() => _query = PerformerQuery(sort: s)),
                ),
              ),
              PagedSliver<Performer>(
                value: ref.watch(provider),
                emptyMessage: context.l10n.performersEmpty,
                emptyIcon: Icons.people_outline,
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  childAspectRatio: 0.62,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 12,
                ),
                onRetry: () => ref.invalidate(provider),
                onLoadMore: () => ref.read(provider.notifier).loadMore(retry: true),
                onGoToPage: (page) => ref.read(provider.notifier).goToPage(page),
                itemBuilder: (_, performer) => PerformerTile(performer: performer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
