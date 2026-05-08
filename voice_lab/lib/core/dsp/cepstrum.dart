import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fftea/fftea.dart';

/// Real cepstrum: c[n] = IFFT(log|FFT(x)|).
///
/// Output length = input length. Quefrency index n corresponds to time
/// lag n / sampleRate (same units as autocorrelation lag).
Float64List realCepstrum(Float64List signal) {
  final n = signal.length;
  final fft = FFT(n);

  final buf = Float64x2List(n);
  for (var i = 0; i < n; i++) {
    buf[i] = Float64x2(signal[i], 0);
  }
  fft.inPlaceFft(buf);

  for (var i = 0; i < n; i++) {
    final mag2 = buf[i].x * buf[i].x + buf[i].y * buf[i].y;
    final logMag = 0.5 * math.log(mag2 + 1e-20);
    buf[i] = Float64x2(logMag, 0);
  }
  fft.inPlaceInverseFft(buf);

  final out = Float64List(n);
  for (var i = 0; i < n; i++) {
    out[i] = buf[i].x;
  }
  return out;
}
