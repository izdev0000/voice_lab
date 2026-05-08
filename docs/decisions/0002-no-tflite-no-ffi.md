# 0002. TFLite/CREPE 불사용, FFI 보류

**Status**: Accepted (2026-05-08)

## Context

피치 추출 후보:
- CREPE / SPICE (TFLite) — 딥러닝 기반 정밀
- pYIN — 클래식, Dart로 직접 구현 가능

DSP 코어(FFT, cepstrum, autocorrelation, 임상 지표 4종)도 C++ 라이브러리(Praat 등)를 FFI로 부르는 옵션 존재.

## Decision

- **피치는 pYIN을 Dart로 직접 구현**
- **DSP 알고리즘 모두 Dart로 구현**, C++/FFI는 Dart perf 측정 후 필요시
- TFLite·자체 모델은 P2 이후에도 도입 안 할 가능성 높음

## Consequences

- 모델 의존성 0, 앱 크기 작음
- 알고리즘은 짧고 검증 가능 (단위 테스트 용이)
- 정확도 부족 사례 발생 시 그때 CREPE 등 도입 검토 (지금은 가지 않음)
- 빌드 복잡도 낮음 (네이티브 toolchain 의존 없음)
