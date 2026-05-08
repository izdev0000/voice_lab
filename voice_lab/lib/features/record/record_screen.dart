import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart' as ja;

import '../../core/models/exercise.dart';
import '../../core/models/pitch.dart';
import 'record_controller.dart';

class RecordScreen extends ConsumerWidget {
  const RecordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(recordControllerProvider);
    final c = ref.read(recordControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('voice_lab')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('운동', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            DropdownButton<Exercise>(
              value: s.exercise,
              onChanged: _busy(s) ? null : (e) => e == null ? null : c.setExercise(e),
              items: Exercise.values
                  .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text('${e.label}  (${e.durationSec}s)'),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            if (s.exercise.needsPitch) ...[
              const Text('음정', style: TextStyle(fontSize: 14)),
              const SizedBox(height: 4),
              DropdownButton<Pitch>(
                value: s.pitch,
                onChanged: _busy(s) ? null : (p) => p == null ? null : c.setPitch(p),
                items: Pitch.values
                    .map((p) => DropdownMenuItem(
                          value: p,
                          child: Text('${p.label}  (${p.hz.toStringAsFixed(1)} Hz)'),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 24),
            ],
            _StatusLine(state: s),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _busy(s) ? null : c.start,
              icon: const Icon(Icons.fiber_manual_record),
              label: const Text('녹음 시작'),
            ),
            const SizedBox(height: 24),
            if (s.lastFile != null) _PlaybackCard(path: s.lastFile!.path),
            if (s.error != null) ...[
              const SizedBox(height: 12),
              Text(s.error!, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
    );
  }

  bool _busy(RecordState s) =>
      s.phase == RecordPhase.guideTone ||
      s.phase == RecordPhase.countdown ||
      s.phase == RecordPhase.recording;
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.state});
  final RecordState state;

  @override
  Widget build(BuildContext context) {
    final txt = switch (state.phase) {
      RecordPhase.idle => '대기 중',
      RecordPhase.guideTone => '🔔 가이드 톤 재생 중...',
      RecordPhase.countdown => '⏱ ${state.countdown}',
      RecordPhase.recording => '🎙 녹음 중 (${state.exercise.durationSec}s)',
      RecordPhase.done => '✅ 저장 완료',
      RecordPhase.error => '⚠️ 오류',
    };
    return Text(txt, style: const TextStyle(fontSize: 16));
  }
}

class _PlaybackCard extends StatefulWidget {
  const _PlaybackCard({required this.path});
  final String path;

  @override
  State<_PlaybackCard> createState() => _PlaybackCardState();
}

class _PlaybackCardState extends State<_PlaybackCard> {
  late final ja.AudioPlayer _player = ja.AudioPlayer()..setFilePath(widget.path);

  @override
  void didUpdateWidget(covariant _PlaybackCard old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) {
      _player.setFilePath(widget.path);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('파일: ${widget.path.split('/').last}',
                style: const TextStyle(fontSize: 12, fontFamily: 'monospace')),
            const SizedBox(height: 8),
            StreamBuilder<ja.PlayerState>(
              stream: _player.playerStateStream,
              builder: (_, snap) {
                final playing = snap.data?.playing ?? false;
                return Row(
                  children: [
                    IconButton(
                      icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                      onPressed: () => playing ? _player.pause() : _player.play(),
                    ),
                    const SizedBox(width: 8),
                    Text(snap.data?.processingState.name ?? '-'),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
