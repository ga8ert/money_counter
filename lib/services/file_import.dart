import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'azix_backup.dart';
import 'import_data.dart';
import 'mm_backup.dart';
import 'table_import.dart';

/// Reads any file we know how to import: this app's own backup, a money
/// app's backup with its
/// own database inside, an Excel workbook or a CSV table.
Future<ImportData> readImportFile(
  Uint8List bytes, {
  required String fileName,
  required String fallbackCurrency,
}) async {
  final own = readAzixBackup(bytes);
  if (own != null) return own;
  final zipAt = _zipStart(bytes);
  if (zipAt != null) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(Uint8List.sublistView(bytes, zipAt));
    } catch (_) {
      throw const ImportException('broken zip');
    }
    final names = [for (final f in archive.files) f.name.toLowerCase()];
    if (names.any((n) => n.endsWith('.db'))) return readMmBackup(bytes);
    if (names.contains('xl/workbook.xml')) {
      return mapTable(
        readXlsx(archive),
        fileName: fileName,
        fallbackCurrency: fallbackCurrency,
      );
    }
    throw const ImportException('unknown archive');
  }
  return mapTable(
    readCsvBytes(bytes),
    fileName: fileName,
    fallbackCurrency: fallbackCurrency,
  );
}

/// Where a zip starts ("PK\3\4"), allowing for a few bytes before it.
int? _zipStart(Uint8List b) {
  for (var i = 0; i + 3 < b.length && i < 4096; i++) {
    if (b[i] == 0x50 &&
        b[i + 1] == 0x4B &&
        b[i + 2] == 0x03 &&
        b[i + 3] == 0x04) {
      return i;
    }
  }
  return null;
}
