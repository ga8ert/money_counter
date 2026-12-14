import 'package:flutter/painting.dart';

/// A set of categories that share one colour.
class CategoryGroup {
  final String id;

  /// Empty for built-in groups: the UI shows a localized default name.
  final String name;

  /// Colour of every category in this group (ARGB).
  final int colorValue;
  final int sortOrder;

  const CategoryGroup({
    required this.id,
    required this.name,
    required this.colorValue,
    this.sortOrder = 0,
  });

  Color get color => Color(colorValue);

  CategoryGroup copyWith({String? name, int? colorValue, int? sortOrder}) =>
      CategoryGroup(
        id: id,
        name: name ?? this.name,
        colorValue: colorValue ?? this.colorValue,
        sortOrder: sortOrder ?? this.sortOrder,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorValue': colorValue,
    'sortOrder': sortOrder,
  };

  factory CategoryGroup.fromJson(Map<String, dynamic> j) => CategoryGroup(
    id: j['id'] as String,
    name: j['name'] as String,
    // Groups saved before they had a colour.
    colorValue:
        (j['colorValue'] as int?) ?? defaultGroupColors[j['id']] ?? 0xFF90A4AE,
    sortOrder: (j['sortOrder'] as int?) ?? 0,
  );
}

const defaultGroupColors = <String, int>{
  'g_living': 0xFFE57373,
  'g_life': 0xFFBA68C8,
};
