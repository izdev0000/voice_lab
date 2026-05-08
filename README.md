# voice_lab

성대 메커니즘(압착/모달/호흡성)을 분석하고, 임상 음성 지표(CPP·H1-H2·Spectral Tilt·HNR)를 자연어로 번역해 보여주는 발성 훈련 앱. Flutter macOS desktop 우선, 본인 발성 추적 도구로 시작.

## 문서 인덱스

- **왜/무엇**: [docs/product.md](docs/product.md)
- **어떻게**: [docs/architecture.md](docs/architecture.md)
- **언제**: [docs/roadmap.md](docs/roadmap.md) — 마일스톤 진행
- **릴리스까지**: [docs/release_checklist.md](docs/release_checklist.md) — 전수 작업 트랙
- **구현 디테일**:
  - [docs/specs/classifier.md](docs/specs/classifier.md) — 임계값 + 메커니즘 분류 로직
  - [docs/specs/exercises.md](docs/specs/exercises.md) — 운동 프로토콜 + 운동별 score
  - [docs/specs/llm_commentary.md](docs/specs/llm_commentary.md) — Claude API 코멘트
  - [docs/specs/database.md](docs/specs/database.md) — drift schema
- **과거 결정**: [docs/decisions/](docs/decisions/) (ADR)
- **Claude Code 컨텍스트**: [CLAUDE.md](CLAUDE.md)
- **원본 brain dump**: [archive/](archive/)

## 코드

[voice_lab/](voice_lab/) — Flutter 프로젝트

```bash
cd voice_lab
flutter run -d macos
```
