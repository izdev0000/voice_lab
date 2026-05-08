# Classifier Spec

메커니즘 3분류 + tilt color + noise level. 모든 임계값은 `core/classifier/thresholds.dart`에 상수로 모음 → M5 게이트에서 본인 청감과 비교해 이 파일 수치만 보정.

## 임계값 (문헌값 시작)

```dart
class VocalThresholds {
  // CPP (dB)
  static const double cppBreathy = 10.0;
  static const double cppModal   = 16.0;

  // H1-H2 (dB)
  static const double h1h2Pressed = 2.0;
  static const double h1h2Breathy = 8.0;

  // Spectral Tilt (dB/octave)
  static const double tiltDark   = -24.0;
  static const double tiltBright = -12.0;

  // HNR (dB)
  static const double hnrNoisy = 10.0;
  static const double hnrClean = 20.0;
}
```

## 분류 로직

```dart
enum Mechanism { pressed, modal, breathy, uncertain }
enum TiltColor { dark, neutral, bright }
enum NoiseLevel { clean, moderate, noisy }

Mechanism classifyMechanism(double cpp, double h1h2) {
  if (cpp >= VocalThresholds.cppModal) {
    if (h1h2 < VocalThresholds.h1h2Pressed) return Mechanism.pressed;
    if (h1h2 > VocalThresholds.h1h2Breathy) return Mechanism.breathy;
    return Mechanism.modal;
  } else if (cpp >= VocalThresholds.cppBreathy) {
    if (h1h2 < VocalThresholds.h1h2Pressed) return Mechanism.pressed;
    return Mechanism.uncertain;
  } else {
    return Mechanism.breathy;
  }
}

TiltColor classifyTilt(double tilt) {
  if (tilt < VocalThresholds.tiltDark)   return TiltColor.dark;
  if (tilt > VocalThresholds.tiltBright) return TiltColor.bright;
  return TiltColor.neutral;
}

NoiseLevel classifyNoise(double hnr) {
  if (hnr >= VocalThresholds.hnrClean) return NoiseLevel.clean;
  if (hnr >= VocalThresholds.hnrNoisy) return NoiseLevel.moderate;
  return NoiseLevel.noisy;
}
```

## 세션 집계

- voiced 프레임만 사용 (unvoiced 제외)
- 4지표는 산술 평균
- 라벨은 mode(빈도 1위)
- 라벨이 균등 분포면 `Mechanism.uncertain`

## 보정 절차 (M5 게이트)

1. 본인 녹음 5–10개 fixture로 분류 결과 출력
2. 청감과 비교
3. 어긋나는 case 정리 → `thresholds.dart` 수치만 조정
4. 분류 로직(if/else 구조) 자체는 건드리지 않음
5. 보정 전후 결과를 `archive/calibration_log.md`에 기록 (참고)

## 색상 매핑 (UI)

- modal → 초록
- breathy → 파랑
- pressed → 주황
- uncertain → 회색
