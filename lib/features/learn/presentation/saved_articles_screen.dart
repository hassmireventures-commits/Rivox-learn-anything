import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../../../shared/design_system/rivox_empty_state.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/bottom_native_ad_slot.dart';
import '../../../shared/widgets/undo_snack_bar.dart';
import 'resource_webview_args.dart';

/// Saved articles from daily packs, paths, and the in-app reader.
class SavedArticlesScreen extends ConsumerWidget {
  const SavedArticlesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final store = ref.watch(articleBookmarkStoreProvider);
    final items = store.items;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedArticlesTitle)),
      body: CustomScrollView(
        slivers: [
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: RivoxEmptyState(
                icon: Icons.bookmark_border_rounded,
                title: l10n.savedArticlesTitle,
                description: l10n.savedArticlesEmpty,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(RivoxSpace.xl),
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: RivoxSpace.lg),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return AppCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        item.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      subtitle: item.topic.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: RivoxSpace.xs),
                              child: Text(item.topic),
                            )
                          : null,
                      trailing: IconButton(
                        tooltip: l10n.articleBookmarkRemove,
                        icon: const Icon(Icons.bookmark_rounded),
                        onPressed: () async {
                          await store.remove(item.url);
                          if (!context.mounted) return;
                          showUndoSnackBar(
                            context,
                            message: l10n.articleBookmarkRemoved,
                            onUndo: () => store.restore(item),
                          );
                        },
                      ),
                      onTap: () => openResourceInApp(
                        context,
                        url: item.url,
                        title: item.title,
                        topic: item.topic,
                      ),
                    ),
                  );
                },
              ),
            ),
          const SliverToBoxAdapter(
            child: ScrollableNativeAdSlot(slotId: 'saved_articles'),
          ),
        ],
      ),
    );
  }
}
