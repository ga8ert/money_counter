import 'package:flutter/widgets.dart';

import '../data/models/account.dart';
import '../data/models/app_category.dart';
import '../data/models/category_group.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The phone's primary language if the app has it, English otherwise.
Locale resolveAppLocale(List<Locale>? deviceLocales) {
  final code = (deviceLocales == null || deviceLocales.isEmpty)
      ? null
      : deviceLocales.first.languageCode;
  for (final l in AppLocalizations.supportedLocales) {
    if (l.languageCode == code) return l;
  }
  return const Locale('en');
}

/// Languages offered in settings, each named in itself.
const appLanguages = <(String, String)>[
  ('uk', 'Українська'),
  ('en', 'English'),
  ('de', 'Deutsch'),
  ('nl', 'Nederlands'),
  ('fr', 'Français'),
  ('it', 'Italiano'),
  ('pl', 'Polski'),
  ('cs', 'Čeština'),
];

// Default (seeded) items are stored with an empty name, so they show up in the
// current UI language. Once the user renames one, their own name is used.

extension AccountTypeL10n on AccountType {
  String label(AppLocalizations l) => switch (this) {
    AccountType.card => l.accountTypeCard,
    AccountType.cash => l.accountTypeCash,
    AccountType.investment => l.accountTypeInvestment,
    AccountType.other => l.accountTypeOther,
  };
}

extension AccountL10n on Account {
  String displayName(AppLocalizations l) => name.isNotEmpty
      ? name
      : switch (id) {
          'a_card' => l.accountTypeCard,
          'a_cash' => l.accountTypeCash,
          'a_invest' => l.accountTypeInvestment,
          _ => type.label(l),
        };
}

extension CategoryL10n on AppCategory {
  String displayName(AppLocalizations l) => name.isNotEmpty
      ? name
      : switch (id) {
          'c_food' => l.catFood,
          'c_home' => l.catHome,
          'c_transport' => l.catTransport,
          'c_fun' => l.catFun,
          'c_health' => l.catHealth,
          'c_salary' => l.catSalary,
          'c_other_in' => l.catOtherIncome,
          _ => l.catOther,
        };
}

extension GroupL10n on CategoryGroup {
  String displayName(AppLocalizations l) => name.isNotEmpty
      ? name
      : switch (id) {
          'g_living' => l.groupLiving,
          'g_life' => l.groupLife,
          _ => '',
        };
}
