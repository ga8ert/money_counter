import 'package:flutter/material.dart';

import '../data/models/app_category.dart';
import '../data/models/category_group.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'category_editor.dart';
import 'widgets/picker_row.dart';

Future<void> openCategoriesScreen(BuildContext context, AppState state) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CategoriesScreen(state: state)),
    );

/// All categories, sorted into their groups: create, regroup, recolour,
/// rename, delete.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, required this.state});

  final AppState state;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  CategoryKind _kind = CategoryKind.expense;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = widget.state;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final cats = state.categoriesOf(_kind);
        final groupIds = state.groups.map((g) => g.id).toSet();
        // Show a group on this tab if it has categories of this kind, or
        // has none at all yet (freshly created).
        final groups = state.sortedGroups.where((g) {
          final all = state.categories.where((c) => c.groupId == g.id);
          return all.isEmpty || all.any((c) => c.kind == _kind);
        }).toList();
        final loose = cats
            .where((c) => c.groupId == null || !groupIds.contains(c.groupId))
            .toList();

        return Scaffold(
          appBar: AppBar(title: Text(l.categories)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              SegmentedButton<CategoryKind>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: CategoryKind.expense,
                    label: Text(l.expense),
                  ),
                  ButtonSegment(
                    value: CategoryKind.income,
                    label: Text(l.income),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: (s) => setState(() => _kind = s.first),
              ),
              const SizedBox(height: 20),
              for (final g in groups) ...[
                _Section(
                  state: state,
                  group: g,
                  title: g.displayName(l),
                  categories: cats.where((c) => c.groupId == g.id).toList(),
                  onAdd: () => showCategoryEditor(
                    context,
                    state,
                    kind: _kind,
                    groupId: g.id,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (loose.isNotEmpty) ...[
                _Section(
                  state: state,
                  group: null,
                  title: l.noGroup,
                  categories: loose,
                ),
                const SizedBox(height: 16),
              ],
              const SizedBox(height: 8),
              // Two equal outlined buttons, centred under the list.
              Row(
                children: [
                  Expanded(
                    child: _AddButton(
                      label: l.addCategory,
                      onPressed: () =>
                          showCategoryEditor(context, state, kind: _kind),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AddButton(
                      label: l.addGroup,
                      onPressed: () => showGroupEditor(context, state),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        // Fully rounded, like the Income / Expense buttons on the home screen.
        shape: const StadiumBorder(),
      ),
      icon: const Icon(Icons.add, size: 20),
      label: Text(label),
    );
  }
}

/// One group (or "No group") as a card: header, then its categories.
class _Section extends StatelessWidget {
  const _Section({
    required this.state,
    required this.group,
    required this.title,
    required this.categories,
    this.onAdd,
  });

  final AppState state;
  final CategoryGroup? group;
  final String title;
  final List<AppCategory> categories;

  /// Adds a category straight into this group.
  final VoidCallback? onAdd;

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
          // Header: tap to rename / recolour / delete the group.
          InkWell(
            onTap: g == null
                ? null
                : () => showGroupEditor(context, state, group: g),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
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
                  if (onAdd != null)
                    IconButton(
                      tooltip: l.newCategory,
                      visualDensity: VisualDensity.compact,
                      onPressed: onAdd,
                      icon: const Icon(Icons.add, size: 20),
                    ),
                  if (g != null)
                    IconButton(
                      tooltip: l.group,
                      visualDensity: VisualDensity.compact,
                      onPressed: () =>
                          showGroupEditor(context, state, group: g),
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (categories.isEmpty) ...[
            Divider(height: 1, color: scheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Text(l.emptyGroup, style: theme.textTheme.bodySmall),
            ),
          ],
          for (final c in categories) ...[
            Divider(height: 1, color: scheme.outlineVariant),
            InkWell(
              onTap: () => showCategoryEditor(context, state, category: c),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                child: Row(
                  children: [
                    ColorDot(color: state.categoryColor(c)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        c.displayName(l),
                        style: theme.textTheme.bodyMedium,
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
          ],
        ],
      ),
    );
  }
}
