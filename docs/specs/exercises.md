# Exercises Spec

P0 운동 3개. 각각 녹음 프로토콜 + score schema 분리.

## 공통 결정

- 모음: **"아" 고정** (P1에서 모음별 비교)
- 음정 입력: **드롭다운** (피아노 UI는 P1+)
- 녹음 종료: **자동** (시간 고정)
- 가이드 톤: 시작 시 1초 사인파 재생 (지속음·메사 디 보체에 필수)

## 1. 슬라이드 (Slide)

**프로토콜**
- 한 호흡에 위→아래 슬라이드 5초
- 시작 음 → 끝 음 드롭다운 (예: A4 → A2)
- 카운트다운 3초 → 자동 녹음 5초

**Score schema (`extras` JSON)**
```json
{
  "smoothness": 0.0,         // F0 1차 미분 점프(>3 semitone/100ms) 횟수의 역수
  "transitions": [            // 라벨 바뀌는 F0 위치 (Hz)
    {"hz": 220.0, "from": "modal", "to": "breathy"}
  ],
  "coverage": 0.0,           // 시작~끝 음 사이 voiced 프레임 비율
  "avgCpp": 0.0,
  "avgHnr": 0.0
}
```

**기여 분석**: 음역대 × 메커니즘 히트맵 (주 데이터 소스)

## 2. 지속음 (Sustain)

**프로토콜**
- 단일 음정 5초 유지
- 음정 드롭다운: C3 / E3 / G3 / B3 / D4 / F4 / A4 (본인 핵심 7개)
- 가이드 톤 1초 → 자동 녹음 5초

**Score schema**
```json
{
  "f0StdevCents": 0.0,       // 비브라토 외 흔들림
  "attackLabel": "modal",    // 첫 200ms 라벨
  "rmsStdev": 0.0,           // 음량 안정도
  "voicedRatio": 0.0         // voiced 프레임 비율
}
```

**기여 분석**: 메커니즘 분류 정확도 (주), CPP/HNR 시계열 추세

## 3. 메사 디 보체 (Messa di voce)

**프로토콜**
- 단일 음정 8초 (piano → forte → piano)
- 음정 드롭다운: 위와 동일
- 가이드 톤 1초 → 자동 녹음 8초
- 비주얼 envelope 가이드는 P1 (P0은 카운트다운만)

**Score schema**
```json
{
  "labels": {                // 시간 3등분 각 라벨
    "p1": "modal",
    "f": "pressed",
    "p2": "modal"
  },
  "maintainRate": 0.67,      // 3구간 라벨 같은 비율
  "volumeRangeDb": 0.0,      // RMS p_min vs f_max 차
  "transitionDb": null       // 라벨 바뀐다면 어느 dB에서 (null = 유지됨)
}
```

**기여 분석**: 음량 변화 시 메커니즘 유지력

## 운동 ↔ 분석 매핑

| 운동 | 히트맵 | 시계열 추세 | 메커니즘 분류 |
|---|---|---|---|
| 슬라이드 | ◎ 주 | △ 평균 | △ 평균 |
| 지속음 | △ 단일 점 | ◎ CPP/HNR | ◎ 정확 |
| 메사 디 보체 | △ | △ | ◎ 음량 강건성 |

## DB 저장

- 공통 4지표 평균은 `aggregates` 컬럼
- 운동별 score는 `aggregates.extras` (JSON 문자열)
- 자세히는 [database.md](database.md)
