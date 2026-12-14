import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_counter/l10n/l10n.dart';

void main() {
  test('every language offered in settings exists and formats', () {
    final codes = {
      for (final l in AppLocalizations.supportedLocales) l.languageCode,
    };
    expect({for (final (c, _) in appLanguages) c}, codes);
    for (final c in codes) {
      final l = lookupAppLocalizations(Locale(c));
      for (final n in [1, 2, 5, 22]) {
        expect(l.walletPending(n), contains('$n'));
      }
      expect(l.importNewAccount('X'), contains('X'));
      expect(l.importSummary(1, 2, 3, 4, 'a', 'b'), contains('b'));
    }
  });
}
