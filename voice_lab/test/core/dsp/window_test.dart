import 'package:flutter_test/flutter_test.dart';
import 'package:voice_lab/core/dsp/window.dart';

void main() {
  test('Hann window: length, endpoints, peak', () {
    final w = hannWindow(8);
    expect(w.length, 8);
    expect(w[0], closeTo(0.0, 1e-12));
    expect(w[4], closeTo(1.0, 1e-12)); // periodic peak at N/2
    // Symmetry around N/2
    expect(w[1], closeTo(w[7], 1e-12));
    expect(w[2], closeTo(w[6], 1e-12));
    expect(w[3], closeTo(w[5], 1e-12));
  });
}
