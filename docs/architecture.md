# Architecture

## 기술 스택

| 영역 | 패키지 |
|---|---|
| 녹음 | `record` (16-bit PCM mono 48kHz WAV) |
| 재생 / 가이드 톤 | `just_audio` |
| FFT | `fftea` |
| DB | `drift` (SQLite) |
| 차트 | `fl_chart` (시계열) + `CustomPaint` (히트맵) |
| 상태 | `flutter_riverpod` |
| 라우팅 | `go_router` |
| 환경 변수 | `flutter_dotenv` (Claude API key) |
| 무거운 연산 | `Isolate` |

플랫폼: **macOS desktop 우선**. 코드 그대로 iOS/Android 이식 가능.

## 안 쓰는 것

- 백엔드 / 서버 / Firebase / 계정 (온디바이스 처리)
- TFLite / CREPE / SPICE (pYIN Dart 직접 구현으로 시작)
- C++/FFI (Dart perf 측정 후 필요시)
- 자체 딥러닝 모델 (Claude API + DB 캐시로 충분)

## 폴더

```
lib/
  core/                       # 순수 Dart, Flutter 의존 없음. 단위 테스트 대상
    dsp/                      # FFT, cepstrum, autocorrelation, window
    metrics/                  # cpp, h1h2, spectral_tilt, hnr
    pitch/                    # pyin
    classifier/               # mechanism_classifier, thresholds
    commentary/               # request_builder, score_bucketizer
  data/                       # I/O. Flutter 의존 OK
    db/                       # drift schema
    audio/                    # WAV io
    llm/                      # claude_client, commentary_cache
  features/                   # UI + Riverpod provider. core/data만 호출
    record/
    analysis/
    heatmap/
    trends/
  app.dart
```

의존 방향: **features → data → core** (역방향 금지).

## 데이터 흐름

```
[Mic] → record → wav_writer → 파일 저장
                                  ↓
                    Isolate ── STFT → pYIN(F0)
                                    → CPP / H1H2 / Tilt / HNR
                                    → Mechanism 분류
                                    → Exercise별 score 산출
                                  ↓
                              drift DB
                                  ↓
                  ┌────────────────┴──────────────┐
                  │                               │
              Claude API                    Riverpod
              (코멘트 생성)                  (UI 상태)
                  │                               │
              DB cache                  [Record][Analysis][Heatmap][Trends]
```

## 분석 파이프라인

1. WAV 로드 (16-bit PCM mono 48kHz 가정)
2. 프레임 분할 (1024 / hop 256 → ~5.3ms 간격)
3. 프레임별: F0 → CPP / H1H2 / Tilt / HNR
4. 프레임별 라벨 = `classifyMechanism(cpp, h1h2)`
5. 운동별 score 산출 (운동 종류에 따라 다름 — [specs/exercises.md](specs/exercises.md))
6. 세션 집계: voiced 프레임 평균 + 우세 라벨 + score JSON
7. Claude API 호출 (캐시 적중 시 스킵) → commentary 저장

## 성능 결정

- 분석은 Isolate 강제. UI 스레드 차단 금지
- 녹음 시 실시간 분석 X (P0은 녹음 끝난 뒤 일괄 분석)
- DB 쓰기 = 배치 (frames 한 세션 → 트랜잭션 1회)
- 히트맵 = `aggregates`에서 읽고, `frames`는 detail 진입 시만

## 임계값 = 단일 보정 지점

- 모든 룰은 `core/classifier/thresholds.dart` 상수로
- M5 게이트에서 본인 청감과 비교 → 이 파일만 수정
- 분류 로직 자체는 건드리지 않음

## 테스트 전략

- `core/*` = 순수 함수, 단위 테스트
- M4 끝나면 본인 녹음 5–10개 fixture로 회귀 테스트
- features/ UI 테스트는 P1

## macOS 권한

- `Info.plist`: `NSMicrophoneUsageDescription`
- `DebugProfile.entitlements` + `Release.entitlements`: `com.apple.security.device.audio-input`
