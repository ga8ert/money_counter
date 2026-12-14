import 'package:flutter/material.dart';

enum CategoryKind { expense, income }

class AppCategory {
  final String id;

  /// Empty for built-in categories: the UI shows a localized default name.
  final String name;
  final int colorValue; // ARGB
  final CategoryKind kind;
  final String? groupId; // null = без групи
  final int sortOrder;

  const AppCategory({
    required this.id,
    required this.name,
    required this.colorValue,
    this.kind = CategoryKind.expense,
    this.groupId,
    this.sortOrder = 0,
  });

  Color get color => Color(colorValue);

  AppCategory copyWith({
    String? name,
    int? colorValue,
    CategoryKind? kind,
    Object? groupId = _unset,
    int? sortOrder,
  }) => AppCategory(
    id: id,
    name: name ?? this.name,
    colorValue: colorValue ?? this.colorValue,
    kind: kind ?? this.kind,
    groupId: identical(groupId, _unset) ? this.groupId : groupId as String?,
    sortOrder: sortOrder ?? this.sortOrder,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorValue': colorValue,
    'kind': kind.name,
    'groupId': groupId,
    'sortOrder': sortOrder,
  };

  factory AppCategory.fromJson(Map<String, dynamic> j) => AppCategory(
    id: j['id'] as String,
    name: j['name'] as String,
    colorValue: j['colorValue'] as int,
    kind: CategoryKind.values.byName(j['kind'] as String),
    groupId: j['groupId'] as String?,
    sortOrder: (j['sortOrder'] as int?) ?? 0,
  );
}

const Object _unset = Object();
