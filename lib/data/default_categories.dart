import 'models/app_category.dart';
import 'models/category_group.dart';

// Names are empty on purpose: the UI shows them in the phone's language
// (see lib/l10n/l10n.dart). Ids must stay stable.

// Categories in a group are drawn in the group's colour; categories without
// a group use their own.
const defaultGroups = <CategoryGroup>[
  CategoryGroup(id: 'g_living', name: '', colorValue: 0xFFE57373, sortOrder: 0),
  CategoryGroup(id: 'g_life', name: '', colorValue: 0xFFBA68C8, sortOrder: 1),
];

const defaultCategories = <AppCategory>[
  AppCategory(
    id: 'c_food',
    name: '',
    colorValue: 0xFFE57373,
    groupId: 'g_living',
    sortOrder: 0,
  ),
  AppCategory(
    id: 'c_home',
    name: '',
    colorValue: 0xFF64B5F6,
    groupId: 'g_living',
    sortOrder: 1,
  ),
  AppCategory(
    id: 'c_transport',
    name: '',
    colorValue: 0xFFFFB74D,
    groupId: 'g_living',
    sortOrder: 2,
  ),
  AppCategory(
    id: 'c_fun',
    name: '',
    colorValue: 0xFFBA68C8,
    groupId: 'g_life',
    sortOrder: 3,
  ),
  AppCategory(
    id: 'c_health',
    name: '',
    colorValue: 0xFF81C784,
    groupId: 'g_life',
    sortOrder: 4,
  ),
  AppCategory(id: 'c_other', name: '', colorValue: 0xFF90A4AE, sortOrder: 5),
  AppCategory(
    id: 'c_salary',
    name: '',
    colorValue: 0xFF4DB6AC,
    kind: CategoryKind.income,
    sortOrder: 6,
  ),
  AppCategory(
    id: 'c_other_in',
    name: '',
    colorValue: 0xFF7986CB,
    kind: CategoryKind.income,
    sortOrder: 7,
  ),
];

/// Ukrainian names that older builds saved. On load they are cleared so the
/// items become translatable; names the user changed are kept.
const legacyDefaultNames = <String, String>{
  'g_living': 'Побут',
  'g_life': 'Життя',
  'c_food': 'Їжа',
  'c_home': 'Дім',
  'c_transport': 'Транспорт',
  'c_fun': 'Розваги',
  'c_health': 'Здоров\'я',
  'c_other': 'Інше',
  'c_salary': 'Зарплата',
  'c_other_in': 'Інше',
  'a_card': 'Картка',
  'a_cash': 'Готівка',
  'a_invest': 'Інвестиції',
};
