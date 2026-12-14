import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/currency.dart';

/// Amount typed on the left, currency chosen on the right, in one row:
///
///   102.00                         € EUR ⇅
class AmountCurrencyField extends StatelessWidget {
  const AmountCurrencyField({
    super.key,
    required this.controller,
    required this.currency,
    required this.onCurrencyChanged,
    this.hintText = '0',
    this.signed = false,
    this.autofocus = false,
    this.compact = false,
    this.textStyle,
    this.onChanged,
  });

  final TextEditingController controller;
  final String currency;
  final ValueChanged<String> onCurrencyChanged;
  final String hintText;

  /// Allow a minus (starting balance can be negative).
  final bool signed;
  final bool autofocus;

  /// Currency button shows only the symbol (narrow layouts like dialogs).
  final bool compact;
  final TextStyle? textStyle;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            autofocus: autofocus,
            keyboardType: TextInputType.numberWithOptions(
              decimal: true,
              signed: signed,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(signed ? r'[0-9.,\-]' : r'[0-9.,]'),
              ),
            ],
            style: textStyle ?? theme.textTheme.headlineMedium,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.zero,
              hintText: hintText,
              hintMaxLines: 1,
            ),
            onChanged: onChanged,
          ),
        ),
        const SizedBox(width: 8),
        CurrencyButton(
          currency: currency,
          compact: compact,
          onChanged: onCurrencyChanged,
        ),
      ],
    );
  }
}

/// Outlined pill "€ EUR ⇅" that opens a menu of currencies.
class CurrencyButton extends StatelessWidget {
  const CurrencyButton({
    super.key,
    required this.currency,
    required this.onChanged,
    this.compact = false,
  });

  final String currency;
  final ValueChanged<String> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return MenuAnchor(
      alignmentOffset: const Offset(0, 4),
      menuChildren: [
        for (final c in supportedCurrencies)
          MenuItemButton(
            leadingIcon: SizedBox(
              width: 24,
              child: Text(
                currencySymbol(c),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            trailingIcon: c == currency
                ? const Icon(Icons.check, size: 18)
                : const SizedBox(width: 18),
            onPressed: () => onChanged(c),
            child: Text(c),
          ),
      ],
      builder: (context, controller, _) => Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () =>
              controller.isOpen ? controller.close() : controller.open(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  currencySymbol(currency),
                  style: theme.textTheme.titleMedium,
                ),
                if (!compact) ...[
                  const SizedBox(width: 6),
                  Text(currency, style: theme.textTheme.bodyMedium),
                ],
                const SizedBox(width: 2),
                Icon(
                  Icons.unfold_more,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
