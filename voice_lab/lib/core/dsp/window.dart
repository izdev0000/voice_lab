import 'dart:math' as math;
import 'dart:typed_data';

/// Periodic Hann window. Preferred for STFT analysis (avoids amplitude bias
/// at boundaries vs. the symmetric form).
Float64List hannWindow(int length) {
  final w = Float64List(length);
  for (var i = 0; i < length; i++) {
    w[i] = 0.5 * (1 - math.cos(2 * math.pi * i / length));
  }
  return w;
}
