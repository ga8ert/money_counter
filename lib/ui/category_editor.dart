import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../data/models/app_category.dart';
import '../data/models/category_group.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'widgets/picker_row.dart';

/// Creates or edits a category. Returns the id of the saved category, or
/// null if nothing was saved (cancelled or deleted).
Future<String?> showCategoryEditor(
  BuildContext context,
  AppState state, {
  AppCategory? category,
  CategoryKind kind = CategoryKind.expense,
  String? groupId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CategoryEditor(
      state: state,
      category: category,
      kind: kind,
      groupId: groupId,
    ),
  );
}

/// Creates or edits a group. Returns the id of the saved group, or null.
Future<String?> showGroupEditor(
  BuildContext context,
  AppState state, {
  CategoryGroup? group,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _GroupEditor(state: state, group: group),
  );
}

// ---------------------------------------------------------------- category

class _CategoryEditor extends StatefulWidget {
  const _CategoryEditor({
    required this.state,
    required this.category,
    required this.kind,
    required this.groupId,
  });

  final AppState state;
  final AppCategory? category;
  final CategoryKind kind;
  final String? groupId;

  @override
  State<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<_CategoryEditor> {
  final _name = TextEditingController();
  bool _nameFilled = false;

  /// Localized name of a built-in category that was never renamed.
  String? _defaultName;

  late CategoryKind _kind = widget.category?.kind ?? widget.kind;
  late String? _groupId = widget.category == null
      ? widget.groupId
      : widget.category!.groupId;
  late int _color =
      widget.category?.colorValue ?? suggestColor(widget.state.usedColors);

  bool get _isEdit => widget.category != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_nameFilled) return;
    _nameFilled = true;
    final c = widget.category;
    if (c == null) return;
    if (c.name.isEmpty) _defaultName = c.displayName(context.l10n);
    _name.text = c.displayName(context.l10n);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final state = widget.state;
    final old = widget.category;
    final c = AppCategory(
      id: old?.id ?? state.newId(),
      name: name == _defaultName ? '' : name,
      colorValue: _color,
      kind: _kind,
      groupId: _groupId,
      sortOrder: old?.sortOrder ?? state.nextCategoryOrder,
    );
    await state.saveCategory(c);
    if (mounted) Navigator.pop(context, c.id);
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await _confirm(
      context,
      title: l.deleteCategoryTitle,
      body: l.deleteCategoryBody,
    );
    if (!ok) return;
    await widget.state.deleteCategory(widget.category!.id);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _newGroup() async {
    final id = await showGroupEditor(context, widget.state);
    if (id != null && mounted) setState(() => _groupId = id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    final state = widget.state;
    final group = state.groupById(_groupId);

    Choice groupChoice(CategoryGroup? g) => g == null
        ? Choice(
            leading: Icon(Icons.remove, size: 16, color: scheme.outline),
            text: l.noGroup,
          )
        : Choice(
            leading: ColorDot(color: g.color),
            text: g.displayName(l),
          );

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => _SheetBody(
        title: _isEdit ? l.category : l.newCategory,
        children: [
          TextField(
            controller: _name,
            autofocus: !_isEdit,
            textCapitalization: TextCapitalization.sentences,
            style: theme.textTheme.titleLarge,
            decoration: InputDecoration(hintText: l.accountNameHint),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
          ),
          if (!_isEdit) ...[
            const SizedBox(height: 12),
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
          ],
          const SizedBox(height: 16),
          _Bordered(
            child: PickerRow<String>(
              label: l.group,
              value: groupChoice(group),
              placeholder: l.noGroup,
              options: [
                ('', groupChoice(null)),
                for (final g in state.sortedGroups) (g.id, groupChoice(g)),
              ],
              selected: _groupId ?? '',
              onSelected: (id) =>
                  setState(() => _groupId = id.isEmpty ? null : id),
              borderRadius: BorderRadius.circular(14),
              createLabel: l.newGroup,
              onCreate: _newGroup,
            ),
          ),
          const SizedBox(height: 20),
          Text(l.color, style: theme.textTheme.bodySmall),
          const SizedBox(height: 10),
          if (group != null)
            // In a group the group's colour wins; edit it on the group.
            Row(
              children: [
                ColorDot(color: group.color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.colorFromGroup(group.displayName(l)),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            )
          else
            PaletteRow(
              selected: _color,
              onChanged: (c) => setState(() => _color = c),
            ),
          const SizedBox(height: 24),
          _Actions(
            onDelete: _isEdit ? _delete : null,
            onSave: _name.text.trim().isEmpty ? null : _save,
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- group

class _GroupEditor extends StatefulWidget {
  const _GroupEditor({required this.state, required this.group});

  final AppState state;
  final CategoryGroup? group;

  @override
  State<_GroupEditor> createState() => _GroupEditorState();
}

class _GroupEditorState extends State<_GroupEditor> {
  final _name = TextEditingController();
  bool _nameFilled = false;
  String? _defaultName;

  late int _color =
      widget.group?.colorValue ?? suggestColor(widget.state.usedColors);

  bool get _isEdit => widget.group != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_nameFilled) return;
    _nameFilled = true;
    final g = widget.group;
    if (g == null) return;
    if (g.name.isEmpty) _defaultName = g.displayName(context.l10n);
    _name.text = g.displayName(context.l10n);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final state = widget.state;
    final old = widget.group;
    final g = CategoryGroup(
      id: old?.id ?? state.newId(),
      name: name == _defaultName ? '' : name,
      colorValue: _color,
      sortOrder: old?.sortOrder ?? state.nextGroupOrder,
    );
    await state.saveGroup(g);
    if (mounted) Navigator.pop(context, g.id);
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await _confirm(
      context,
      title: l.deleteGroupTitle,
      body: l.deleteGroupBody,
    );
    if (!ok) return;
    await widget.state.deleteGroup(widget.group!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;

    return _SheetBody(
      title: _isEdit ? l.group : l.newGroup,
      children: [
        TextField(
          controller: _name,
          autofocus: !_isEdit,
          textCapitalization: TextCapitalization.sentences,
          style: theme.textTheme.titleLarge,
          decoration: InputDecoration(hintText: l.accountNameHint),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 20),
        Text(l.color, style: theme.textTheme.bodySmall),
        const SizedBox(height: 10),
        PaletteRow(
          selected: _color,
          onChanged: (c) => setState(() => _color = c),
        ),
        const SizedBox(height: 24),
        _Actions(
          onDelete: _isEdit ? _delete : null,
          onSave: _name.text.trim().isEmpty ? null : _save,
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ shared

/// Row of colour swatches; the chosen one gets a ring.
class PaletteRow extends StatelessWidget {
  const PaletteRow({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final ring = Theme.of(context).colorScheme.onSurface;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final c in categoryPalette)
          GestureDetector(
            onTap: () => onChanged(c),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 30,
              height: 30,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 1.5,
                  color: c == selected ? ring : Colors.transparent,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(c),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Bordered extends StatelessWidget {
  const _Bordered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );
}

class _Actions extends StatelessWidget {
  const _Actions({required this.onDelete, required this.onSave});

  final VoidCallback? onDelete;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      children: [
        if (onDelete != null)
          TextButton(
            onPressed: onDelete,
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            child: Text(l.delete),
          ),
        const Spacer(),
        FilledButton(onPressed: onSave, child: Text(l.save)),
      ],
    );
  }
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String body,
}) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.delete),
        ),
      ],
    ),
  );
  return ok == true;
}
