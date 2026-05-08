import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:voice_lab/core/dsp/cepstrum.dart';
import 'package:voice_lab/core/dsp/window.dart';

void main() {
  test('Real cepstrum: 440Hz peak at quefrency ~109 samples (48kHz)', () {
    const fs = 48000;
    const n = 2048;
    const freq = 440.0;
    final win = hannWindow(n);
    final sig = Float64List(n);
    for (var i = 0; i < n; i++) {
      sig[i] = math.sin(2 * math.pi * freq * i / fs) * win[i];
    }

    final c = realCepstrum(sig);

    // Search peak in quefrency window 1ms..15ms = 48..720 samples at 48kHz
    var peak = 0;
    var peakVal = double.negativeInfinity;
    for (var q = 48; q <= 720; q++) {
      if (c[q] > peakVal) {
        peakVal = c[q];
        peak = q;
      }
    }
    // Period for 440Hz at 48kHz = 109.09 samples
    expect(peak, inInclusiveRange(105, 113));
  });
}
