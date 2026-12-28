import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'settings_backup.dart';

/// Gets a backup off the device and back onto it; replaced in tests.
abstract interface class BackupFiles {
  /// Hands [content] to the system share sheet as a file called [name].
  /// [origin] anchors the sheet's popover on iPad.
  Future<void> share(String content, String name, Rect origin);

  /// The content of a file the user picks, or null if they didn't. Throws
  /// a [BackupException] for a file that can't be a backup.
  Future<String?> pick();
}

class PlatformBackupFiles implements BackupFiles {
  const PlatformBackupFiles();

  @override
  Future<void> share(String content, String name, Rect origin) async {
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(Uint8List.fromList(utf8.encode(content)), mimeType: 'application/json')],
      fileNameOverrides: [name],
      sharePositionOrigin: origin,
    ));
  }

  @override
  Future<String?> pick() async {
    // Android's pickers know JSON files by various types, some only as
    // plain or binary data: the content is checked instead.
    const json = XTypeGroup(
      label: 'JSON',
      extensions: ['json'],
      mimeTypes: ['application/json', 'text/plain', 'application/octet-stream'],
      uniformTypeIdentifiers: ['public.json'],
    );
    final file = await openFile(acceptedTypeGroups: const [json]);
    if (file == null) return null;
    try {
      if (await file.length() > maxBackupBytes) throw const BackupException(BackupError.invalid);
      return utf8.decode(await file.readAsBytes());
    } on FormatException {
      throw const BackupException(BackupError.invalid);
    }
  }
}

final backupFilesProvider = Provider<BackupFiles>((ref) => const PlatformBackupFiles());
