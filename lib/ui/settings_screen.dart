import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/currency.dart';
import '../core/money.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'backup_import.dart';
import 'budget.dart';
import 'merchants_screen.dart';
import 'wallet_setup_screen.dart';

Future<void> openSettingsScreen(BuildContext context, AppState state) {
  // A good moment to make sure the rates shown below are current.
  state.refreshRates();
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => SettingsScreen(state: state)));
}

/// Settings, each item in its own card.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final updated = state.ratesUpdatedAt;
        final cards = <Widget>[
          _ChoiceCard(
            title: l.mainCurrency,
            footer: [
              l.currencyNote,
              updated == null
                  ? l.ratesNotLoaded
                  : l.ratesUpdated(
                      DateFormat.yMMMd(l.localeName).format(updated),
                    ),
            ],
            children: [
              for (final code in supportedCurrencies)
                ChoiceChip(
                  label: Text('$code  ${currencySymbol(code)}'),
                  selected: state.currency == code,
                  onSelected: (_) => state.setCurrency(code),
                ),
            ],
          ),
          _NavCard(
            icon: Icons.track_changes_outlined,
            title: l.monthlyBudget,
            subtitle: switch (state.monthlyBudget) {
              final b? => Money.format(b, currency: state.currency),
              null => l.budgetOff,
            },
            onTap: () => showBudgetDialog(context, state),
          ),
          _ChoiceCard(
            title: l.language,
            children: [
              // Language names stay in their own language on purpose.
              for (final (code, name) in <(String?, String)>[
                (null, l.languageSystem),
                ...appLanguages,
              ])
                ChoiceChip(
                  label: Text(name),
                  selected: state.language == code,
                  onSelected: (_) => state.setLanguage(code),
                ),
            ],
          ),
          _ChoiceCard(
            title: l.theme,
            children: [
              for (final (mode, name, icon) in [
                (null, l.themeSystem, Icons.brightness_auto_outlined),
                ('light', l.themeLight, Icons.light_mode_outlined),
                ('dark', l.themeDark, Icons.dark_mode_outlined),
              ])
                ChoiceChip(
                  avatar: Icon(icon, size: 18),
                  label: Text(name),
                  selected: state.theme == mode,
                  onSelected: (_) => state.setTheme(mode),
                ),
            ],
          ),
          _NavCard(
            icon: Icons.storefront_outlined,
            title: l.merchants,
            subtitle: l.merchantsSubtitle,
            onTap: () => openMerchantsScreen(context, state),
          ),
          // Wallet import works through iOS Shortcuts only.
          if (theme.platform == TargetPlatform.iOS)
            _NavCard(
              icon: Icons.wallet_outlined,
              title: l.walletConnect,
              subtitle: l.walletConnectSubtitle,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const WalletSetupScreen(),
                ),
              ),
            ),
          _NavCard(
            icon: Icons.file_upload_outlined,
            title: l.exportData,
            subtitle: l.exportDataSubtitle,
            onTap: () => exportBackupFlow(context, state),
          ),
          _NavCard(
            icon: Icons.file_download_outlined,
            title: l.importBackup,
            subtitle: l.importBackupSubtitle,
            onTap: () => importBackupFlow(context, state),
          ),
          const _AboutCard(),
        ];

        return Scaffold(
          appBar: AppBar(title: Text(l.settings)),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  cards[i],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A card that opens another screen or flow.
class _NavCard extends StatelessWidget {
  const _NavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/// A card with a heading and a row of chips to choose from.
class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.children,
    this.footer = const [],
  });

  final String title;
  final List<Widget> children;
  final List<String> footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: children),
            if (footer.isNotEmpty) const SizedBox(height: 12),
            for (final f in footer)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(f, style: theme.textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}

/// Who made the app: the studio's mark, a few words, site and e-mail.
class _AboutCard extends StatelessWidget {
  const _AboutCard();

  static const _site = 'https://azentix.net';
  static const _email = 'contact@azentix.net';

  void _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.aboutDeveloper, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            Row(
              children: [
                const AzentixLogo(size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Azentix',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(l.aboutTagline, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l.aboutText, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: () => _open(_site),
                  icon: const Icon(Icons.language, size: 18),
                  label: const Text('azentix.net'),
                ),
                TextButton.icon(
                  onPressed: () => _open('mailto:$_email'),
                  icon: const Icon(Icons.mail_outline, size: 18),
                  label: const Text(_email),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: Text(
                '© ${DateTime.now().year} Azentix',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The studio's mark, as on azentix.net: a white "A" on a rounded square
/// in the site's teal over its dark navy.
class AzentixLogo extends StatelessWidget {
  const AzentixLogo({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.29),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF00AFB9), Color(0xFF0081A7), Color(0xFF0A1628)],
          stops: [0, 0.55, 1],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        'A',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.5,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}
