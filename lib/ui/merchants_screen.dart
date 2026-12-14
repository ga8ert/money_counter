import 'package:flutter/material.dart';

import '../data/models/app_category.dart';
import '../data/models/category_group.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'widgets/picker_row.dart';

Future<void> openMerchantsScreen(BuildContext context, AppState state) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => MerchantsScreen(state: state)),
    );

typedef _Merchant = ({String key, String name, AppCategory category});

/// Every remembered shop, sorted the way categories are: a card per group,
/// inside it each category with the shops filed there. Tap a shop to move
/// it to another category or forget it.
class MerchantsScreen extends StatelessWidget {
  const MerchantsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final merchants = state.merchants;
        final byCategory = <String, List<_Merchant>>{};
        for (final m in merchants) {
          (byCategory[m.category.id] ??= []).add(m);
        }
        // Categories in the order of the categories screen.
        final cats =
            state.categories.where((c) => byCategory.containsKey(c.id)).toList()
              ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        final groupIds = {for (final g in state.groups) g.id};
        final loose = cats
            .where((c) => c.groupId == null || !groupIds.contains(c.groupId))
            .toList();

        return Scaffold(
          appBar: AppBar(title: Text(l.merchants)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              if (merchants.isEmpty)
                Text(l.noMerchants, style: theme.textTheme.bodyMedium),
              for (final g in state.sortedGroups)
                if (cats.where((c) => c.groupId == g.id).toList()
                    case final inGroup when inGroup.isNotEmpty) ...[
                  _GroupCard(
                    state: state,
                    group: g,
                    title: g.displayName(l),
                    categories: inGroup,
                    merchants: byCategory,
                  ),
                  const SizedBox(height: 16),
                ],
              if (loose.isNotEmpty)
                _GroupCard(
                  state: state,
                  group: null,
                  title: l.noGroup,
                  categories: loose,
                  merchants: byCategory,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.state,
    required this.group,
    required this.title,
    required this.categories,
    required this.merchants,
  });

  final AppState state;
  final CategoryGroup? group;
  final String title;
  final List<AppCategory> categories;
  final Map<String, List<_Merchant>> merchants;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    final g = group;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                if (g != null) ...[
                  ColorDot(color: g.color),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: g == null
                        ? theme.textTheme.bodySmall
                        : theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ),
          for (final c in categories) ...[
            Divider(height: 1, color: scheme.outlineVariant),
            // Category: a small heading above its shops.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  ColorDot(color: state.categoryColor(c)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      c.displayName(l),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${merchants[c.id]!.length}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            for (final m in merchants[c.id]!)
              InkWell(
                onTap: () => _showMerchantSheet(context, state, m),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(36, 10, 12, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          m.name,
                          style: theme.textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

/// Moves a shop to another category of the same kind, or forgets it.
Future<void> _showMerchantSheet(
  BuildContext context,
  AppState state,
  _Merchant m,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final l = context.l10n;
      final cats = state.categoriesOf(m.category.kind);
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            Text(m.name, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            for (final c in cats)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ColorDot(color: state.categoryColor(c)),
                minLeadingWidth: 10,
                title: Text(c.displayName(l)),
                trailing: c.id == m.category.id
                    ? const Icon(Icons.check, size: 20)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  state.setMerchantCategory(m.key, c.id);
                },
              ),
            Divider(height: 24, color: scheme.outlineVariant),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.delete_outline),
              title: Text(l.forgetMerchant),
              subtitle: Text(l.forgetMerchantNote),
              onTap: () {
                Navigator.pop(context);
                state.forgetMerchant(m.key);
              },
            ),
          ],
        ),
      );
    },
  );
}
