import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:record/record.dart';

import '../../core/models/exercise.dart';
import '../../core/models/pitch.dart';
import '../storage/paths.dart';

class RecorderService {
  RecorderService([AudioRecorder? recorder]) : _rec = recorder ?? AudioRecorder();

  final AudioRecorder _rec;

  Future<bool> hasPermission() => _rec.hasPermission();

  Future<File> record({
    required Exercise exercise,
    Pitch? pitch,
  }) async {
    if (!await _rec.hasPermission()) {
      throw StateError('Microphone permission denied');
    }

    final dir = await recordingsDir();
    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
    final pitchTag = pitch != null ? '_${pitch.label}' : '';
    final path = p.join(dir.path, '${stamp}_${exercise.name}$pitchTag.wav');

    await _rec.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 48000,
        numChannels: 1,
      ),
      path: path,
    );

    await Future.delayed(Duration(seconds: exercise.durationSec));
    final stopped = await _rec.stop();
    return File(stopped ?? path);
  }

  Future<void> dispose() => _rec.dispose();
}
