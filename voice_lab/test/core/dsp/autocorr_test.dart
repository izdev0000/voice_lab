import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:voice_lab/core/dsp/autocorr.dart';

void main() {
  test('Autocorrelation: 440Hz peak at lag ~109 samples (48kHz)', () {
    const fs = 48000;
    const n = 1024;
    const freq = 440.0;
    final sig = Float64List(n);
    for (var i = 0; i < n; i++) {
      sig[i] = math.sin(2 * math.pi * freq * i / fs);
    }

    final r = autocorrelation(sig, maxLag: 400);

    // Peak inside voiced lag range (excluding lag=0)
    var peak = 0;
    var peakVal = double.negativeInfinity;
    for (var l = 50; l < r.length; l++) {
      if (r[l] > peakVal) {
        peakVal = r[l];
        peak = l;
      }
    }
    // 48000/440 ≈ 109.09
    expect(peak, inInclusiveRange(106, 112));
  });

  test('Autocorrelation: r[0] = sum of squares', () {
    final sig = Float64List.fromList([1.0, 2.0, 3.0, 4.0]);
    final r = autocorrelation(sig);
    expect(r[0], closeTo(1 + 4 + 9 + 16, 1e-12));
  });
}
