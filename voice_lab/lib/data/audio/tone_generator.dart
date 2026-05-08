import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'wav_writer.dart';

const int _toneSampleRate = 48000;

/// Generates a sine-wave WAV (mono 16-bit @ 48kHz) at [hz] for [durationMs].
/// Includes a 10ms linear fade in/out to avoid clicks.
Future<File> generateSineWav(
  File file, {
  required double hz,
  int durationMs = 1000,
  double amplitude = 0.5,
}) async {
  final n = (_toneSampleRate * durationMs / 1000).round();
  final samples = Int16List(n);
  final twoPiF = 2 * math.pi * hz;
  final fadeSamples = (_toneSampleRate * 0.01).round(); // 10ms

  for (var i = 0; i < n; i++) {
    final t = i / _toneSampleRate;
    var s = math.sin(twoPiF * t) * amplitude;

    if (i < fadeSamples) {
      s *= i / fadeSamples;
    } else if (i > n - fadeSamples) {
      s *= (n - i) / fadeSamples;
    }

    samples[i] = (s * 32767).clamp(-32768, 32767).toInt();
  }

  return writeWavMono16(file, samples: samples, sampleRate: _toneSampleRate);
}
