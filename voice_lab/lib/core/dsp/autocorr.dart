import 'dart:typed_data';

/// Direct autocorrelation r[l] = Σ x[i] * x[i+l] for l in [0, maxLag).
/// O(N * maxLag). For N=1024 and maxLag=N, ~1M ops/frame — acceptable.
Float64List autocorrelation(Float64List signal, {int? maxLag}) {
  final lag = maxLag ?? signal.length;
  final n = signal.length;
  final out = Float64List(lag);
  for (var l = 0; l < lag; l++) {
    var sum = 0.0;
    final upper = n - l;
    for (var i = 0; i < upper; i++) {
      sum += signal[i] * signal[i + l];
    }
    out[l] = sum;
  }
  return out;
}
