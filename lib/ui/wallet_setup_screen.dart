import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';

/// iCloud link of a ready-made "Azix" shortcut. Empty = none yet:
/// the guide then adds the app's action straight into the automation.
const walletShortcutUrl = '';

/// Step-by-step guide for the Shortcuts "Transaction" automation that sends
/// every Apple Pay payment to the app (see AddWalletPaymentIntent).
class WalletSetupScreen extends StatelessWidget {
  const WalletSetupScreen({super.key, this.shortcutUrl = walletShortcutUrl});

  final String shortcutUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final hasShortcut = shortcutUrl.isNotEmpty;
    final steps = [
      l.walletStep1,
      l.walletStep2,
      l.walletStep3,
      if (hasShortcut)
        l.walletStep4Shortcut
      else ...[
        l.walletStep4Action,
        l.walletStep5Action,
      ],
      l.walletStep6,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.walletConnect)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Text(l.walletIntro, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 24),
          if (hasShortcut) ...[
            _BigButton(
              filled: true,
              icon: Icons.add,
              label: l.walletAddShortcut,
              onPressed: () => _open(shortcutUrl),
            ),
            const SizedBox(height: 12),
          ],
          _BigButton(
            filled: !hasShortcut,
            icon: Icons.open_in_new,
            label: l.walletOpenShortcuts,
            onPressed: () => _open('shortcuts://'),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(
                children: [
                  for (var i = 0; i < steps.length; i++)
                    _Step(number: i + 1, text: steps[i]),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.check_circle_outline, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(l.walletCheck, style: theme.textTheme.bodyMedium),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l.walletNote,
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  static Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: TextStyle(
                color: scheme.onPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({
    required this.filled,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final bool filled;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(54)),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
    return filled
        ? FilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 20),
            label: Text(label),
          )
        : OutlinedButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 20),
            label: Text(label),
          );
  }
}
