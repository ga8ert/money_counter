/// Colours a category or group can take — the only colour in the app.
const categoryPalette = <int>[
  0xFFE57373, // red
  0xFFF06292, // pink
  0xFFBA68C8, // purple
  0xFF9575CD, // violet
  0xFF7986CB, // indigo
  0xFF64B5F6, // blue
  0xFF4DD0E1, // cyan
  0xFF4DB6AC, // teal
  0xFF81C784, // green
  0xFFDCE775, // lime
  0xFFFFB74D, // orange
  0xFFA1887F, // brown
  0xFF90A4AE, // grey
];

/// First palette colour nobody uses yet, so new items stand out.
int suggestColor(Iterable<int> used) {
  final taken = used.toSet();
  return categoryPalette.firstWhere(
    (c) => !taken.contains(c),
    orElse: () => categoryPalette.first,
  );
}
