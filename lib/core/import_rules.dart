/// Key under which a card or merchant name is remembered, so "MONO",
/// "mono " and "Mono" count as the same card.
String ruleKey(String name) =>
    name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
