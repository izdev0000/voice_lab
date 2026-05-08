# LLM Commentary Spec

자연어 코멘트는 Claude API로 생성. 캐시 적중 시 DB에서 즉시 재사용.

## 모델

- **Claude Haiku 4.5** (`claude-haiku-4-5-20251001`)
- 정형 출력(JSON), 본인용 코멘트 품질엔 충분
- Sonnet 비교는 P1 게이트에서

## 프라이버시 약속

- **wav는 절대 보내지 않음**
- 보내는 것은 추출된 수치 + exercise 메타뿐
- "녹음은 디바이스에서만 처리" 약속 그대로 유지

## 호출 시점

- 분석 완료 직후 자동
- 캐시 적중 시 API 호출 없이 DB에서 반환
- 오프라인/실패 시: 메커니즘 라벨만 표시 (코멘트 빈 칸). hardcoded 폴백 만들지 않음

## Request schema

```json
{
  "exercise": "sustain",
  "targetPitch": "G3",
  "duration_ms": 5000,
  "mechanism": "breathy",
  "tilt": "neutral",
  "noise": "noisy",
  "metrics": {
    "cpp": 9.4,
    "h1h2": 9.1,
    "tilt_db_oct": -18.2,
    "hnr": 8.3
  },
  "scores": {
    "f0_stdev_cents": 12.1,
    "attack_label": "breathy",
    "rms_stdev": 0.04
  }
}
```

## Response schema (JSON 강제)

```json
{
  "title": "공기가 새는 G3",
  "oneLiner": "성대가 완전히 안 붙고 있어요.",
  "detail": "...",
  "advice": "허밍이나 Straw로 시작해서 모달로 가져가보세요."
}
```

응답은 4필드 고정. 검증 실패 시 재호출 1회.

## 캐시 키

```
{exercise}_{mechanism}_{tilt}_{noise}_{scoreBucket}
```

- `scoreBucket` = 운동별 score를 low/mid/high 3단계 버킷화한 문자열
  - 예 (sustain): `f0Stdev_low`, `attack_modal`, `rms_mid` 결합
- 본인용은 패턴 다양성 적어 적중률 높음 (월 30회 → 실 호출 5–10회)

## Prompt caching

- system prompt + 분류 룰 설명 부분은 prompt cache 활용
- input cost ~90% 절감 (Anthropic prompt caching feature)

## 비용 추정 (사용자당)

| 시나리오 | 월 호출 | 비용/월 |
|---|---|---|
| Mid-tier (30 sess, 캐시 80%) | 6 | $0.009 |
| Heavy (300 sess, 캐시 90%) | 30 | $0.045 |

→ 광고 ARPU 대비 무시 가능 ([decisions/0005](../decisions/0005-no-deep-learning.md) 참조).

## 코드 위치

```
lib/
  core/commentary/
    request_builder.dart      # aggregates → API request
    score_bucketizer.dart     # 캐시 키 생성
    response_schema.dart      # 응답 검증
  data/llm/
    claude_client.dart        # HTTP + prompt cache header
    commentary_cache.dart     # DB 캐시 wrap
```

## API 키 관리

- `.env` 파일 (gitignore)
- `flutter_dotenv`로 로드
- P2(일반 사용자) 단계엔 서버 프록시 또는 사용자 BYO 키 검토
