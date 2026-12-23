import 'dart:convert';

import 'package:drift/drift.dart';

import 'database.dart';

/// Larger files cannot be a backup made by this app in normal use.
const maxBackupBytes = 50 * 1024 * 1024;

const _format = 'blunderguard-backup';

/// Everything the player has done, as readable JSON.
Future<Uint8List> createBackup(AppDatabase db, DateTime now) =>
    db.transaction(() async {
      final tables = <String, Object?>{};
      for (final table in db.allTables) {
        final rows = await db
            .customSelect('SELECT * FROM "${table.actualTableName}"')
            .get();
        tables[table.actualTableName] = [for (final row in rows) row.data];
      }
      return utf8.encode(
        jsonEncode({
          'format': _format,
          'schema': db.schemaVersion,
          'created': now.toUtc().toIso8601String(),
          'tables': tables,
        }),
      );
    });

/// Replaces all data with the backup in [bytes]. Throws a [FormatException]
/// and changes nothing if it is not a complete, valid backup.
Future<void> restoreBackup(AppDatabase db, Uint8List bytes) async {
  if (bytes.length > maxBackupBytes) {
    throw const FormatException('The file is too large');
  }
  final tables = switch (jsonDecode(utf8.decode(bytes))) {
    {
      'format': _format,
      'schema': final int schema,
      'tables': final Map<String, dynamic> tables,
    }
        // Raise this together with a conversion when a table changes.
        when schema == db.schemaVersion =>
      tables,
    _ => throw const FormatException('Not a usable backup'),
  };
  try {
    await db.transaction(() async {
      // Rows can refer to each other, so check references once all are in.
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final table in db.allTables) {
        await db.delete(table).go();
      }
      for (final table in db.allTables) {
        final rows = tables[table.actualTableName];
        if (rows is! List<dynamic>) {
          throw FormatException('Missing table', table.actualTableName);
        }
        final names = {for (final column in table.$columns) column.name};
        for (final row in rows) {
          if (row is! Map<String, dynamic> ||
              row.length != names.length ||
              !names.containsAll(row.keys)) {
            throw FormatException('Unexpected columns', table.actualTableName);
          }
          // Reading a row back checks the type of every value.
          await table.map(row);
          final columns = row.keys.map((name) => '"$name"').join(', ');
          final marks = List.filled(row.length, '?').join(', ');
          await db.customInsert(
            'INSERT INTO "${table.actualTableName}" ($columns) VALUES ($marks)',
            variables: [
              for (final value in row.values) Variable<Object>(value),
            ],
          );
        }
      }
    });
  } on FormatException {
    rethrow;
  } catch (e) {
    throw FormatException('Damaged backup: $e');
  }
  db.markTablesUpdated(db.allTables);
}
