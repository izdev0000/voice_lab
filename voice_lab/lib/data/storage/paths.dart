import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// `~/Library/Application Support/co.byeongjun.voice_lab/recordings`
Future<Directory> recordingsDir() async {
  final base = await getApplicationSupportDirectory();
  final dir = Directory(p.join(base.path, 'recordings'));
  if (!await dir.exists()) await dir.create(recursive: true);
  return dir;
}

/// Temp dir for guide tones. Regenerated on demand, not persisted.
Future<Directory> toneCacheDir() async {
  final base = await getApplicationSupportDirectory();
  final dir = Directory(p.join(base.path, 'tones'));
  if (!await dir.exists()) await dir.create(recursive: true);
  return dir;
}
