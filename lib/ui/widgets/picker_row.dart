import 'package:flutter/material.dart';

/// What a picker shows for one option.
class Choice {
  const Choice({required this.leading, required this.text});

  final Widget leading;
  final String text;
}

/// "Label ........ [icon] Value ⌄" — opens a menu of options under itself.
class PickerRow<T> extends StatelessWidget {
  const PickerRow({
    super.key,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.borderRadius,
    this.createLabel,
    this.onCreate,
  });

  final String label;
  final Choice? value;
  final String placeholder;
  final List<(T, Choice)> options;
  final T? selected;
  final ValueChanged<T> onSelected;
  final BorderRadius borderRadius;

  /// Optional last menu item, e.g. "+ New category".
  final String? createLabel;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, box) => MenuAnchor(
        alignmentOffset: const Offset(0, 4),
        style: MenuStyle(
          minimumSize: WidgetStatePropertyAll(Size(box.maxWidth, 0)),
          maximumSize: WidgetStatePropertyAll(Size(box.maxWidth, 420)),
        ),
        menuChildren: [
          for (final (id, choice) in options)
            MenuItemButton(
              leadingIcon: SizedBox(
                width: 20,
                child: Center(child: choice.leading),
              ),
              trailingIcon: id == selected
                  ? const Icon(Icons.check, size: 18)
                  : null,
              onPressed: () => onSelected(id),
              child: Text(choice.text),
            ),
          if (onCreate != null && createLabel != null) ...[
            if (options.isNotEmpty)
              Divider(height: 9, color: scheme.outlineVariant),
            MenuItemButton(
              leadingIcon: const SizedBox(
                width: 20,
                child: Icon(Icons.add, size: 18),
              ),
              onPressed: onCreate,
              child: Text(createLabel!),
            ),
          ],
        ],
        builder: (context, controller, _) => InkWell(
          borderRadius: borderRadius,
          onTap: () =>
              controller.isOpen ? controller.close() : controller.open(),
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.only(left: 14, right: 8),
              child: Row(
                children: [
                  Text(label, style: theme.textTheme.bodySmall),
                  const SizedBox(width: 12),
                  // Value hugs the chevron on the right; a long name is cut.
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (value != null) ...[
                          IconTheme.merge(
                            data: IconThemeData(color: scheme.onSurface),
                            child: value!.leading,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              value!.text,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ] else
                          Flexible(
                            child: Text(
                              placeholder,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.unfold_more,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small round colour swatch (category colours).
class ColorDot extends StatelessWidget {
  const ColorDot({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
