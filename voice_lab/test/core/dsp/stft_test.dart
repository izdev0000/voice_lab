import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:voice_lab/core/dsp/stft.dart';

void main() {
  test('STFT: 440Hz sine peaks near bin 9 at 48kHz/1024', () {
    const fs = 48000;
    const n = 4096;
    const freq = 440.0;
    final sig = Float64List.fromList(
      List.generate(n, (i) => math.sin(2 * math.pi * freq * i / fs)),
    );

    final res = computeStft(sig);
    expect(res.frames, isNotEmpty);
    expect(res.config.binHz, closeTo(46.875, 1e-6));

    final mag = res.magnitude(0);
    var peak = 0;
    var peakMag = 0.0;
    for (var i = 1; i < mag.length; i++) {
      if (mag[i] > peakMag) {
        peakMag = mag[i];
        peak = i;
      }
    }
    // 440 / 46.875 ≈ 9.39 → bin 9 or 10 with Hann leakage
    expect(peak, inInclusiveRange(8, 10));
  });
}
