# 0003. 분류 임계값은 문헌값으로 시작

**Status**: Accepted (2026-05-08)

## Context

메커니즘 3분류는 CPP / H1-H2 / spectral tilt / HNR 임계값으로 구현. 임계값 출처 후보:
- 문헌값 (음성치료/발성과학 표준)
- 본인 녹음으로 캘리브레이션

본인 발성 컨텍스트(말소리 fry, 두성/팔세토 위주, G3 아래 미발달)는 일반 분포에서 벗어나 있음.

## Decision

**문헌값으로 시작. 라벨이 본인 청감과 어긋나면 그때 보정.**

## Consequences

- M5 게이트에서 fixture 5–10개로 청감 비교 후 `thresholds.dart` 수치만 조정
- 분류 로직(if/else) 자체는 건드리지 않음 — 단일 보정 지점 유지
- 본인 발성 편향이 있는 만큼 한 번의 보정은 거의 확실히 필요
- 보정 기록은 `archive/calibration_log.md`에 남김
