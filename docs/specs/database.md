# Database Spec

drift (SQLite). 온디바이스 저장만.

## 테이블

### `sessions`
녹음 메타.

```dart
class Sessions extends Table {
  IntColumn      get id          => integer().autoIncrement()();
  TextColumn     get exercise    => text()();        // slide|sustain|messa
  DateTimeColumn get startedAt   => dateTime()();
  IntColumn      get durationMs  => integer()();
  TextColumn     get wavPath     => text()();
  IntColumn      get sampleRate  => integer()();
  TextColumn     get targetPitch => text().nullable()();  // sustain/messa: G3 등
}
```

### `frames`
프레임 시계열 (5.3ms 간격, ~190fps). 추세/히트맵의 원천.

```dart
class Frames extends Table {
  IntColumn  get id        => integer().autoIncrement()();
  IntColumn  get sessionId => integer().references(Sessions, #id)();
  IntColumn  get tMs       => integer()();
  RealColumn get f0        => real().nullable()();
  RealColumn get cpp       => real()();
  RealColumn get h1h2      => real()();
  RealColumn get tilt      => real()();
  RealColumn get hnr       => real()();
  TextColumn get label     => text()();              // Mechanism.name
  BoolColumn get voiced    => boolean()();
}
```

인덱스:
- `(sessionId)` — detail 조회
- `(voiced, f0)` — 히트맵 음역대 쿼리

### `aggregates`
세션당 1행. 화면 표시용 캐시 + 운동별 score.

```dart
class Aggregates extends Table {
  IntColumn    get id             => integer().autoIncrement()();
  IntColumn    get sessionId      => integer().references(Sessions, #id)();
  TextColumn   get exercise       => text()();
  RealColumn   get avgCpp         => real()();
  RealColumn   get avgH1h2        => real()();
  RealColumn   get avgTilt        => real()();
  RealColumn   get avgHnr         => real()();
  TextColumn   get dominantLabel  => text()();
  TextColumn   get patternKey     => text()();       // mechanism_tilt_noise
  TextColumn   get extras         => text()();       // 운동별 score JSON
  TextColumn   get commentaryKey  => text()();       // LLM 캐시 키
  TextColumn   get commentaryJson => text().nullable()();  // {title,oneLiner,detail,advice}
}
```

### `commentary_cache`
LLM 응답 캐시. `aggregates.commentaryJson`은 세션 한 건의 응답, 이 테이블은 키별 재사용 풀.

```dart
class CommentaryCache extends Table {
  TextColumn     get key       => text()();          // primary key
  TextColumn     get response  => text()();          // JSON 전문
  DateTimeColumn get createdAt => dateTime()();
}
```

## 운동별 `extras` 형식

[exercises.md](exercises.md) 참조. 요약:

- **slide**: `{smoothness, transitions[], coverage, avgCpp, avgHnr}`
- **sustain**: `{f0StdevCents, attackLabel, rmsStdev, voicedRatio}`
- **messa**: `{labels{p1,f,p2}, maintainRate, volumeRangeDb, transitionDb}`

P0은 JSON 문자열로 저장. P1에서 별도 테이블 필요해지면 정규화.

## 쓰기 패턴

- 한 세션 분석 = 트랜잭션 1회
- frames 한 번에 bulk insert
- aggregates / commentary는 분석 완료 후 즉시 upsert
- LLM 호출은 별도 트랜잭션 (실패해도 분석 결과 유지)

## 마이그레이션

drift 자동 마이그레이션 사용. P0 단계는 schema v1, 변경 시 schema_version 증가.

## 데이터 위치 (macOS)

`~/Library/Application Support/co.byeongjun.voice_lab/`
- `voice_lab.sqlite` — DB
- `recordings/<sessionId>.wav` — 원본 wav
