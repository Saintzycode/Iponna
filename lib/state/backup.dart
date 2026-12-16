import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'prefs.dart';

/// Lets the user save the ledger JSON as a file. Returns false when canceled.
Future<bool> saveBackupFile(String contents) async {
  final stamp = DateTime.now().toIso8601String().substring(0, 10);
  final saved = await FilePicker.saveFile(
    dialogTitle: 'Save Iponna backup',
    fileName: 'iponna-backup-$stamp.json',
    mimeType: 'application/json',
    bytes: Uint8List.fromList(utf8.encode(contents)),
  );
  return saved != null;
}

/// Lets the user pick a backup file and returns its contents, or null if canceled.
Future<String?> pickBackupFile() async {
  final files = await FilePicker.pickFiles(
    dialogTitle: 'Choose an Iponna backup',
    type: FileType.custom,
    allowedExtensions: ['json'],
  );
  if (files.isEmpty) return null;
  return utf8.decode(await files.first.readAsBytes());
}

/// Short label for the last successful export shown in Settings.
String lastBackupLabel(DateTime? at) {
  if (at == null) return 'Never';
  final now = DateTime.now();
  final days = DateTime(now.year, now.month, now.day)
      .difference(DateTime(at.year, at.month, at.day))
      .inDays;
  if (days == 0) return 'Today';
  if (days == 1) return 'Yesterday';
  final month = at.month.toString().padLeft(2, '0');
  final day = at.day.toString().padLeft(2, '0');
  return '${at.year}-$month-$day';
}

final lastBackupProvider =
    NotifierProvider<LastBackup, DateTime?>(LastBackup.new);

class LastBackup extends Notifier<DateTime?> {
  static const prefsKey = 'iponna.lastBackup.v1';

  @override
  DateTime? build() {
    final raw = ref.watch(prefsProvider).getString(prefsKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> markNow() async {
    final now = DateTime.now();
    state = now;
    await ref.read(prefsProvider).setString(prefsKey, now.toIso8601String());
  }
}
