import 'dart:math' as math;

enum Pitch {
  c3(midi: 48, label: 'C3'),
  e3(midi: 52, label: 'E3'),
  g3(midi: 55, label: 'G3'),
  b3(midi: 59, label: 'B3'),
  d4(midi: 62, label: 'D4'),
  f4(midi: 65, label: 'F4'),
  a4(midi: 69, label: 'A4');

  final int midi;
  final String label;

  const Pitch({required this.midi, required this.label});

  double get hz => 440.0 * math.pow(2, (midi - 69) / 12.0).toDouble();
}
