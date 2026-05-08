import 'dart:typed_data';

import 'package:fftea/fftea.dart';

import 'window.dart';

class StftConfig {
  const StftConfig({
    this.frameSize = 1024,
    this.hopSize = 256,
    this.sampleRate = 48000,
  });

  final int frameSize;
  final int hopSize;
  final int sampleRate;

  double get binHz => sampleRate / frameSize;
  int get numBins => frameSize ~/ 2 + 1;
}

class StftResult {
  StftResult(this.frames, this.config, this.signalLength);
  final List<Float64x2List> frames; // each = full FFT (size = frameSize)
  final StftConfig config;
  final int signalLength;

  /// Magnitude spectrum (positive frequencies only) for [frameIndex].
  Float64List magnitude(int frameIndex) {
    final f = frames[frameIndex];
    final out = Float64List(config.numBins);
    for (var i = 0; i < out.length; i++) {
      out[i] = f[i].x * f[i].x + f[i].y * f[i].y;
    }
    for (var i = 0; i < out.length; i++) {
      out[i] = out[i] > 0 ? out[i] : 0;
    }
    return out;
  }
}

StftResult computeStft(Float64List signal, [StftConfig cfg = const StftConfig()]) {
  final fft = FFT(cfg.frameSize);
  final win = hannWindow(cfg.frameSize);
  final n = signal.length;
  final frames = <Float64x2List>[];

  for (var off = 0; off + cfg.frameSize <= n; off += cfg.hopSize) {
    final buf = Float64x2List(cfg.frameSize);
    for (var i = 0; i < cfg.frameSize; i++) {
      buf[i] = Float64x2(signal[off + i] * win[i], 0);
    }
    fft.inPlaceFft(buf);
    frames.add(buf);
  }

  return StftResult(frames, cfg, n);
}
