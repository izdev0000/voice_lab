# Claude Code 컨텍스트

발성 메커니즘 분석 앱. Flutter macOS desktop. 본인용 추적 도구로 시작.

## 작업 시 주의

- **P0 외 기능 제안 금지**. P0 = 메커니즘 3분류 / 음역대 히트맵 / 운동 3개 시계열
- **raw 수치를 1차 화면에 노출 금지**. 자연어 코멘트가 항상 1순위
- **시중 앱 따라가지 말 것** (피치 매칭/게임화/카라오케 = 차별점 흐림)
- **분석 알고리즘은 Dart 우선**. perf 측정 전엔 FFI/TFLite 제안하지 말 것
- **자체 딥러닝 모델 제안 금지**. Claude API + 캐시로 충분 ([decisions/0005](docs/decisions/0005-no-deep-learning.md))
- **하드코딩 패턴 라이브러리 만들지 말 것**. LLM이 처리 ([decisions/0004](docs/decisions/0004-claude-api-for-commentary.md))
- **임계값 보정 시 `core/classifier/thresholds.dart`만 수정**. 분류 로직(if/else)은 건드리지 않음

## 핵심 문서

- 무엇/왜: [docs/product.md](docs/product.md)
- 어떻게: [docs/architecture.md](docs/architecture.md)
- 진행: [docs/roadmap.md](docs/roadmap.md)
- 구현 디테일: [docs/specs/](docs/specs/)
- 결정 이력: [docs/decisions/](docs/decisions/)

## 코드

[voice_lab/](voice_lab/). 의존 방향: `features → data → core` (역방향 금지).

## 빌드

```bash
cd voice_lab && flutter run -d macos
```

## 본인 발성 컨텍스트 (참고)

말소리 fry 베이스, 두성/팔세토(B3-D5) 위주, G3 아래 흉성/모달 미발달. 분류 임계값이 일반 분포와 어긋날 가능성 있음 → M5 게이트 필수.
