enum Exercise {
  slide(label: '슬라이드', durationSec: 5, needsPitch: false, needsGuideTone: false),
  sustain(label: '지속음', durationSec: 5, needsPitch: true, needsGuideTone: true),
  messa(label: '메사 디 보체', durationSec: 8, needsPitch: true, needsGuideTone: true);

  final String label;
  final int durationSec;
  final bool needsPitch;
  final bool needsGuideTone;

  const Exercise({
    required this.label,
    required this.durationSec,
    required this.needsPitch,
    required this.needsGuideTone,
  });
}
