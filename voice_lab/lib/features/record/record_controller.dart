import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart' as ja;
import 'package:path/path.dart' as p;

import '../../core/models/exercise.dart';
import '../../core/models/pitch.dart';
import '../../data/audio/recorder.dart';
import '../../data/audio/tone_generator.dart';
import '../../data/storage/paths.dart';

enum RecordPhase { idle, guideTone, countdown, recording, done, error }

class RecordState {
  const RecordState({
    this.exercise = Exercise.sustain,
    this.pitch = Pitch.g3,
    this.phase = RecordPhase.idle,
    this.countdown = 0,
    this.lastFile,
    this.error,
  });

  final Exercise exercise;
  final Pitch pitch;
  final RecordPhase phase;
  final int countdown;
  final File? lastFile;
  final String? error;

  RecordState copyWith({
    Exercise? exercise,
    Pitch? pitch,
    RecordPhase? phase,
    int? countdown,
    File? lastFile,
    String? error,
    bool clearError = false,
  }) =>
      RecordState(
        exercise: exercise ?? this.exercise,
        pitch: pitch ?? this.pitch,
        phase: phase ?? this.phase,
        countdown: countdown ?? this.countdown,
        lastFile: lastFile ?? this.lastFile,
        error: clearError ? null : (error ?? this.error),
      );
}

class RecordController extends Notifier<RecordState> {
  late final RecorderService _recorder;
  final _tonePlayer = ja.AudioPlayer();

  @override
  RecordState build() {
    _recorder = RecorderService();
    ref.onDispose(() {
      _recorder.dispose();
      _tonePlayer.dispose();
    });
    return const RecordState();
  }

  void setExercise(Exercise e) => state = state.copyWith(exercise: e);
  void setPitch(Pitch p) => state = state.copyWith(pitch: p);

  Future<void> start() async {
    if (state.phase != RecordPhase.idle && state.phase != RecordPhase.done) return;

    try {
      state = state.copyWith(phase: RecordPhase.idle, clearError: true);

      if (state.exercise.needsGuideTone) {
        state = state.copyWith(phase: RecordPhase.guideTone);
        await _playGuideTone(state.pitch);
      }

      for (var i = 3; i >= 1; i--) {
        state = state.copyWith(phase: RecordPhase.countdown, countdown: i);
        await Future.delayed(const Duration(seconds: 1));
      }

      state = state.copyWith(phase: RecordPhase.recording, countdown: 0);
      final file = await _recorder.record(
        exercise: state.exercise,
        pitch: state.exercise.needsPitch ? state.pitch : null,
      );

      state = state.copyWith(phase: RecordPhase.done, lastFile: file);
    } catch (e) {
      state = state.copyWith(phase: RecordPhase.error, error: e.toString());
    }
  }

  Future<void> _playGuideTone(Pitch pitch) async {
    final dir = await toneCacheDir();
    final file = File(p.join(dir.path, 'tone_${pitch.label}.wav'));
    if (!await file.exists()) {
      await generateSineWav(file, hz: pitch.hz, durationMs: 1000);
    }
    await _tonePlayer.setFilePath(file.path);
    await _tonePlayer.play();
    await _tonePlayer.processingStateStream
        .firstWhere((s) => s == ja.ProcessingState.completed);
  }
}

final recordControllerProvider =
    NotifierProvider<RecordController, RecordState>(RecordController.new);
