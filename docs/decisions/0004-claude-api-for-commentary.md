# 0004. 자연어 코멘트는 Claude API + DB 캐시

**Status**: Accepted (2026-05-08)

## Context

자연어 코멘트 생성 후보:
- Hardcoded 패턴 라이브러리 (예: 12개 키 + 사전 작성문)
- Claude API로 매번 생성 + 캐시
- 자체 딥러닝 모델

운동별 score까지 곱해지면 hardcoded 패턴은 조합 폭발(수백 개) → 사람이 다 못 씀. 일관성도 떨어짐.

## Decision

**Claude API + DB 캐시.** Haiku 4.5로 시작.

프라이버시: wav는 절대 보내지 않음. 추출된 수치 + exercise 메타만 텍스트로 전송. "녹음은 디바이스에서만 처리" 약속 그대로 유지.

## Consequences

- 패턴 라이브러리 작업 0
- 캐시 적중 시 무료, 실 호출 비용은 무시 가능 (mid-tier $0.009/월)
- 광고 ARPU($0.12/월) 대비 마진 93%
- 오프라인 시 코멘트 빈 칸 (hardcoded 폴백 안 만듦)
- DB에 캐시 데이터 자연 축적 → 미래 패턴 분석 데이터셋
- API 키 관리 필요 (`.env`, P2엔 서버 프록시 검토)
