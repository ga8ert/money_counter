import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/money.dart';
import '../data/models/pending_import.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';

/// Wallet payments that rules could not place yet. Tap one to sort it.
class PendingImportsCard extends StatelessWidget {
  const PendingImportsCard({
    super.key,
    required this.state,
    required this.onOpen,
  });

  static const _maxShown = 5;

  final AppState state;
  final void Function(PendingImport item) onOpen;

  @override
  Widget build(BuildContext context) {
    final items = state.pendingImports.reversed.toList(); // newest first
    if (items.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    final time = DateFormat.MMMd(l.localeName).add_Hm();
    final hidden = items.length - _maxShown;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.walletInboxTitle,
                    style: theme.textTheme.titleSmall,
                    semanticsLabel: l.walletPending(items.length),
                  ),
                ),
                _CountBadge(count: items.length),
              ],
            ),
          ),
          for (final p in items.take(_maxShown)) ...[
            Divider(height: 1, color: scheme.outlineVariant),
            InkWell(
              onTap: () => onOpen(p),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.merchant ?? l.unknownMerchant,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [?p.card, time.format(p.receivedAt)].join(' · '),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      p.amountMinor == null
                          ? p.rawAmount
                          // Wallet: positive = purchase, so show money out.
                          : Money.format(
                              -p.amountMinor!,
                              currency:
                                  p.currency ??
                                  state.accountCurrency(
                                    state.accountForImport(p),
                                  ),
                              sign: true,
                            ),
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(width: 4),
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
          if (hidden > 0) ...[
            Divider(height: 1, color: scheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              child: Text('+$hidden', style: theme.textTheme.bodySmall),
            ),
          ],
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 22),
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 7),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          color: scheme.onPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
