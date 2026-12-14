import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../core/money.dart';
import '../data/models/money_transaction.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';

const widgetAppGroup = 'group.com.azentix.azix.shared';
const _dataKey = 'widget_data';
const _iOSWidget = 'MoneyWidget';

/// What the home-screen widget shows: everything already formatted in the
/// app language, so the native widget only draws it. Date formatting for
/// [locale] must be initialized (initializeDateFormatting).
Map<String, Object?> buildWidgetData(AppState state, Locale locale) {
  final l = lookupAppLocalizations(locale);
  final lang = locale.languageCode;
  return Intl.withLocale(lang, () {
    final cur = state.currency;
    final month = state.monthTotals;
    final now = DateTime.now();
    final monthName = DateFormat('LLLL', lang).format(now);
    String hex(Color c) =>
        '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

    final safe = state.safeToSpend(now: now);
    final budget = state.monthlyBudget;
    return {
      'theme': state.theme,
      // Raw figures: the widget works out "safe to spend today" itself, so
      // it stays right after midnight without the app running.
      if (safe != null && budget != null)
        'safe': {
          'label': l.safeToday,
          'overLabel': l.overToday,
          'budget': budget,
          'spentMonth': safe.spentMonth,
          'spentToday': safe.spentToday,
          'day': DateFormat('yyyy-MM-dd').format(now),
          'currency': cur,
          'locale': lang,
        },
      'balanceLabel': l.totalBalance,
      'balance': Money.format(state.totalBalanceMinor, currency: cur),
      'month': monthName[0].toUpperCase() + monthName.substring(1),
      'income': Money.format(month.income, currency: cur, sign: true),
      'expense': Money.format(-month.expense, currency: cur, sign: true),
      'incomeLabel': l.income,
      'expenseLabel': l.expense,
      'recentLabel': l.history,
      'empty': l.noTransactions,
      'recent': [
        for (final MoneyTransaction t in state.transactions.take(4))
          () {
            final c = state.categoryById(t.categoryId);
            return {
              'title': t.isTransfer
                  ? l.transfer
                  : t.merchant ?? c?.displayName(l) ?? t.note ?? l.noCategory,
              'sub':
                  '${state.accountById(t.accountId)?.displayName(l) ?? ''}'
                  ' · ${DateFormat.MMMd(lang).format(t.date)}',
              'amount': Money.format(
                t.signedMinor,
                currency: state.accountCurrency(t.accountId),
                sign: true,
              ),
              'color': c == null ? '#9E9E9E' : hex(state.categoryColor(c)),
            };
          }(),
      ],
    };
  });
}

/// Keeps the iOS widget in step with the app: rewrites its data (debounced)
/// whenever the state changes and asks WidgetKit to redraw.
class HomeWidgetSync {
  HomeWidgetSync(this.state);

  final AppState state;
  Timer? _debounce;
  String? _last;

  void start() {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    HomeWidget.setAppGroupId(widgetAppGroup).catchError((_) => null);
    state.addListener(_schedule);
    _schedule();
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _push);
  }

  Future<void> _push() async {
    final locale =
        state.locale ?? resolveAppLocale(PlatformDispatcher.instance.locales);
    // May run before Flutter has loaded the date names for this language.
    await initializeDateFormatting(locale.languageCode);
    final json = jsonEncode(buildWidgetData(state, locale));
    if (json == _last) return;
    try {
      await HomeWidget.saveWidgetData<String>(_dataKey, json);
      await HomeWidget.updateWidget(iOSName: _iOSWidget);
      _last = json;
    } on PlatformException {
      // No App Group (e.g. signing without it): the widget keeps old data.
    } on MissingPluginException {
      // Tests.
    }
  }
}
