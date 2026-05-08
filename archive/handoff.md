# HANDOFF DOC — 발성연습 앱 (Flutter macOS)

> Claude Code에게 넘기는 구현 지시서. 이 문서 하나로 컨텍스트 완결.

---

## 프로젝트 한 줄 요약

성대 메커니즘(압착/모달/호흡성)을 실시간 분석하고, 임상 음성 지표(CPP·H1-H2·Spectral Tilt·HNR)를 일반 사용자 언어로 번역해 보여주는 발성 훈련 앱. 피치 맞추기 게임 아님. 본인 발성 추적 도구.

---

## 기술 스택 (확정, 변경 금지)

| 영역 | 패키지 |
|---|---|
| 녹음 | `record` |
| 재생 | `just_audio` |
| FFT | `fftea` |
| DB | `drift` (SQLite) |
| 차트 | `fl_chart` + `CustomPaint` |
| 상태관리 | `flutter_riverpod` |
| 라우팅 | `go_router` |
| 무거운 연산 | `Isolate` |

- 플랫폼: **macOS desktop 우선** (코드 그대로 iOS/Android 이식 예정)
- 백엔드/서버/Firebase **없음** — 온디바이스 처리 전용
- CREPE/SPICE/TFLite **없음** — pYIN Dart 직접 구현
- C++/FFI **없음** — Dart perf 측정 후 필요시 추가

### macOS 권한 (프로젝트 생성 시 반드시 설정)

```xml
<!-- macos/Runner/Info.plist -->
<key>NSMicrophoneUsageDescription</key>
<string>발성 분석을 위해 마이크가 필요합니다.</string>
```

```xml
<!-- DebugProfile.entitlements AND Release.entitlements -->
<key>com.apple.security.device.audio-input</key>
<true/>
```

---

## 폴더 구조

```
lib/
  core/
    dsp/
      window.dart          # Hann window
      stft.dart            # STFT (frame_size=1024, hop=256)
      cepstrum.dart        # 실수 캡스트럼
      autocorr.dart        # 자기상관
    metrics/
      cpp.dart             # Cepstral Peak Prominence
      h1h2.dart            # H1-H2 진폭 차
      spectral_tilt.dart   # 0~5kHz 로그 스펙트럼 선형 회귀
      hnr.dart             # Harmonics-to-Noise Ratio
    pitch/
      pyin.dart            # pYIN F0 추정 (80~800Hz)
    classifier/
      thresholds.dart      # 임계값 상수 (유일한 보정 지점)
      mechanism_classifier.dart
      session_summarizer.dart
      pattern_library.dart # 패턴 키 12개 + 사전 분석문
  data/
    db/
      app_database.dart    # drift schema
    audio/
      wav_writer.dart      # 16-bit PCM mono 48kHz WAV
  features/
    record/                # 녹음 화면
    analysis/              # 세션 분석 결과 화면
    heatmap/               # 음역대×메커니즘 히트맵
    trends/                # 시계열 추세 차트
  app.dart
```

---

## MVP 스코프 (P0만 구현)

### P0 — 이것만 만든다

1. **메커니즘 3분류 엔진** (압착 / 모달 / 호흡성)
   - 입력: CPP + H1-H2 + Spectral Tilt + HNR
   - 출력: 패턴 키 → 사전 분석문 (title / oneLiner / detail)

2. **음역대 × 메커니즘 히트맵**
   - X축: 반음 단위 C2–C6
   - Y축: 날짜
   - 셀 색: 우세 메커니즘 (초록=모달, 파랑=호흡성, 주황=압착, 회색=미분류)

3. **운동 3개 시계열 추적**
   - 슬라이드 / 지속음 / 메사 디 보체
   - 같은 운동을 날짜별로 나열한 line chart

### P0에서 의도적으로 제외

- 음정 맞추기 게임
- 점수·배지·리더보드
- 카라오케·노래 따라부르기
- 소셜/공유 기능
- 백엔드 동기화

---

## 구현 마일스톤

### M0. 프로젝트 셋업 (반나절)
```bash
flutter create vocalmech --platforms=macos
cd vocalmech
# pubspec.yaml에 위 패키지 추가
# 권한 파일 편집
flutter run -d macos
```
✅ 완료 조건: 빈 앱이 macOS에서 빌드·실행됨

### M1. 녹음 → WAV 저장 (1일)
- `wav_writer.dart`: 16-bit PCM mono 48kHz
- 녹음 화면: 운동 드롭다운(슬라이드/지속음/메사디보체) + REC/STOP 버튼 + 재생 확인

✅ 완료 조건: 녹음 → 파일 저장 → 재생 성공

### M2. DSP 기초 + 단위 테스트 (2일)
- `window.dart`: Hann
- `stft.dart`: frame_size=1024, hop=256, 48kHz 기준
- `cepstrum.dart`: 실수 캡스트럼
- `autocorr.dart`: 자기상관
- **단위 테스트**: 440Hz 사인파 입력 → 각 함수 출력 검증

✅ 완료 조건: `flutter test` 전체 통과

### M3. 피치 추출 (1.5일)
- `pyin.dart`: raw YIN 우선, 80–800Hz 탐색, voiced/unvoiced flag
- HMM smoothing은 후순위

✅ 완료 조건: 440Hz 사인파 + 본인 녹음 F0 합리적

### M4. 임상 지표 4종 (3일)
- `cpp.dart`: 캡스트럼 1–15ms 구간 피크 prominence
- `h1h2.dart`: F0 기반 H1/H2 amplitude (dB 차이)
- `spectral_tilt.dart`: 0–5kHz 로그 스펙트럼 선형 회귀 기울기
- `hnr.dart`: 자기상관 기반

✅ 완료 조건: 프레임별 4지표 시계열 출력, 각 단위 테스트 통과

**M4 게이트**: 본인 녹음 5–10개 fixture로 고정 → 이후 회귀 방지

### M5. 메커니즘 분류기 (1일)

`thresholds.dart`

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

`mechanism_classifier.dart`

```dart
enum Mechanism { pressed, modal, breathy, uncertain }
enum TiltColor  { dark, neutral, bright }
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

String patternKey(Mechanism m, TiltColor t, NoiseLevel n) =>
    '${m.name}_${t.name}_${n.name}';
```

✅ 완료 조건: 프레임별 라벨 출력

**M5 게이트**: 라벨 vs 본인 청감 비교 → 어긋나면 `thresholds.dart` 수치만 조정

### M6. DB + 분석 파이프라인 (1.5일)

drift schema:

```dart
// sessions
class Sessions extends Table {
  IntColumn    get id        => integer().autoIncrement()();
  TextColumn   get exercise  => text()();          // slide|sustain|messa
  DateTimeColumn get startedAt => dateTime()();
  IntColumn    get durationMs => integer()();
  TextColumn   get wavPath   => text()();
  IntColumn    get sampleRate => integer()();
}

// frames
class Frames extends Table {
  IntColumn    get id        => integer().autoIncrement()();
  IntColumn    get sessionId => integer().references(Sessions, #id)();
  IntColumn    get tMs       => integer()();       // 프레임 시작 ms
  RealColumn   get f0        => real().nullable()();
  RealColumn   get cpp       => real()();
  RealColumn   get h1h2      => real()();
  RealColumn   get tilt      => real()();
  RealColumn   get hnr       => real()();
  TextColumn   get label     => text()();          // Mechanism.name
  BoolColumn   get voiced    => boolean()();
}

// aggregates
class Aggregates extends Table {
  IntColumn    get id           => integer().autoIncrement()();
  IntColumn    get sessionId    => integer().references(Sessions, #id)();
  TextColumn   get exercise     => text()();
  RealColumn   get avgCpp       => real()();
  RealColumn   get avgH1h2      => real()();
  RealColumn   get avgTilt      => real()();
  RealColumn   get avgHnr       => real()();
  TextColumn   get dominantLabel => text()();
  TextColumn   get patternKey   => text()();       // "modal_neutral_clean" 등
}
```

분석 잡: WAV → STFT → 피치 → 지표 → 분류 → DB 저장. **Isolate에서 실행**.

✅ 완료 조건: 녹음 후 자동 분석·DB 적재

### M7. 분석 결과 화면 (1.5일)

- 타임라인: F0 라인 + 배경색 = 메커니즘 라벨
- 평균 지표 카드 (CPP / H1-H2 / HNR)
- 패턴 분석문 카드 (title + oneLiner + detail 펼치기)

UI 구조:
```
┌─────────────────────────────────┐
│  🟢 균형 잡힌 발성               │
│  "성대가 적당히 붙어 깨끗하게     │
│   진동하고 있어요."              │
├─────────────────────────────────┤
│  CPP   18.7 dB  ↑ 모달 범위    │
│  H1-H2  +4.2 dB  ↑ 균형 접촉   │
│  HNR   21.3 dB  ↑ 깨끗한 진동  │
├─────────────────────────────────┤
│  [자세히 보기 ↓]                │
│  흉성과 두성이 자연스럽게 섞인   │
│  모달 발성 상태입니다 ...        │
└─────────────────────────────────┘
```

raw 수치는 기본 숨김, 탭으로 펼침. 자연어가 항상 1순위.

✅ 완료 조건: 녹음 직후 분석 결과 화면으로 이동

### M8. 음역대 × 메커니즘 히트맵 (1일)

- X: 반음 단위 C2–C6 (MIDI 36–84)
- Y: 날짜
- 셀 색: 우세 메커니즘 (초록=modal, 파랑=breathy, 주황=pressed, 회색=uncertain/없음)
- CustomPaint 직접 구현

✅ 완료 조건: G3 아래 분포 시각 확인 가능

### M9. 시계열 추세 (1일)

- 운동별 평균 CPP line chart (fl_chart)
- 날짜 필터, 운동별 탭 전환

✅ 완료 조건: 날짜별 CPP/HNR 추세 확인 가능

---

## 패턴 라이브러리 (pattern_library.dart 전문)

패턴 키 = `Mechanism_TiltColor_NoiseLevel`. Fallback = `uncertain_neutral_noisy`.

```dart
const Map<String, PatternMessage> patternLibrary = {

  // MODAL ─────────────────────────────────────────────────────

  'modal_neutral_clean': PatternMessage(
    title: '균형 잡힌 발성',
    oneLiner: '성대가 적당히 붙어 깨끗하게 진동하고 있어요.',
    detail: '흉성과 두성이 자연스럽게 섞인 모달 발성 상태입니다. '
            '성대 접촉이 균형 잡혀 있고 잡음도 적습니다. '
            '이 음역대에서 이 패턴이 반복된다면 훈련이 잘 되고 있다는 신호예요.',
  ),

  'modal_bright_clean': PatternMessage(
    title: '밝고 균형 잡힌 발성',
    oneLiner: '두성 울림이 실린 건강한 모달이에요.',
    detail: '모달 접촉이 유지되면서 고배음(두성 울림)도 풍부합니다. '
            '클래식 창법의 ring/squillo에 가까운 상태입니다. '
            '소리가 앞으로 잘 나오고 있어요.',
  ),

  'modal_dark_clean': PatternMessage(
    title: '어두운 모달',
    oneLiner: '접촉은 좋은데 고배음이 부족해요.',
    detail: '성대 접촉은 균형 잡혀 있지만 배음 구조가 어둡습니다. '
            '의도적인 어두운 음색이라면 정상이지만, '
            '의도하지 않았다면 후두가 낮게 눌려 있거나 혀 뒤쪽이 막고 있을 수 있어요.',
  ),

  'modal_neutral_moderate': PatternMessage(
    title: '약간 거친 모달',
    oneLiner: '접촉은 되는데 소리가 약간 거칩니다.',
    detail: '메커니즘은 모달이지만 성대 진동에 약간의 불규칙성이 있습니다. '
            '피로하거나 워밍업 전일 때 흔히 나타납니다. '
            '억지로 누르지 말고 허밍이나 립트릴로 먼저 풀어보세요.',
  ),

  // PRESSED ───────────────────────────────────────────────────

  'pressed_neutral_clean': PatternMessage(
    title: '과도한 성대 압착',
    oneLiner: '목을 조이고 있어요. 소리가 눌려 나오고 있습니다.',
    detail: '성대가 필요 이상으로 강하게 붙어 있습니다. '
            '힘 있는 흉성처럼 느껴지지만 성대에 부담이 큰 상태예요. '
            '소리를 조금 줄이고 흘려보내듯 내보세요. '
            '메사 디 보체 연습이 도움됩니다.',
  ),

  'pressed_dark_moderate': PatternMessage(
    title: '압착 + 어두운 음색',
    oneLiner: '성대도 조이고 소리도 막혀있어요.',
    detail: '성대 과압착에 배음 구조까지 어두운 상태입니다. '
            '"목에서 나오는 소리"라고 느껴지는 전형적인 패턴이에요. '
            '후두가 눌려 있을 가능성이 높습니다. '
            '턱을 내리고 뒤쪽 공간을 열면서 소리를 가볍게 해보세요.',
  ),

  'pressed_bright_clean': PatternMessage(
    title: '압착된 두성/팔세토',
    oneLiner: '팔세토가 억지로 눌려 나오고 있어요.',
    detail: '두성/팔세토 음역에서 성대를 과도하게 조이고 있습니다. '
            '소리가 쨍하거나 날카롭게 들릴 수 있어요. '
            '"짜내는 팔세토"라 부르는 상태입니다. '
            '힘을 빼고 공기를 흘려보내듯 가볍게 내보세요.',
  ),

  // BREATHY ───────────────────────────────────────────────────

  'breathy_neutral_noisy': PatternMessage(
    title: '공기가 새는 발성',
    oneLiner: '성대가 완전히 붙지 않아 바람소리가 섞이고 있어요.',
    detail: '성대 접촉이 부족해서 공기가 새고 있습니다. '
            '"바람소리 섞인 두성" 또는 breathy 발성 상태예요. '
            '허밍이나 Straw Phonation으로 접촉을 서서히 늘려보세요.',
  ),

  'breathy_bright_noisy': PatternMessage(
    title: '두성/팔세토 — 접촉 부족',
    oneLiner: '두성 울림은 있는데 접촉이 아직 부족해요.',
    detail: '고배음(두성 울림)은 풍부하지만 성대 접촉이 약해서 바람소리가 함께 납니다. '
            '"열린 팔세토"에 가까운 상태예요. '
            '이 구간에서 CPP를 높이는 것이 믹스/두성 개발의 핵심 과제입니다. '
            '메사 디 보체로 볼륨을 천천히 높이면서 접촉을 강화해보세요.',
  ),

  'breathy_dark_noisy': PatternMessage(
    title: '허스키 + 공기 새는 발성',
    oneLiner: '소리가 어둡고 새고 있어요.',
    detail: '성대 접촉이 약하면서 배음도 어둡습니다. '
            '성대 피로, 워밍업 전 상태, 또는 Fry에서 모달로 전환 직전에 나타납니다. '
            '억지로 올리지 말고 SOVT 허밍으로 시작하세요.',
  ),

  // UNCERTAIN / 전환 구간 ─────────────────────────────────────

  'uncertain_neutral_moderate': PatternMessage(
    title: '레지스터 전환 구간',
    oneLiner: '흉성과 두성 사이 경계에 있어요.',
    detail: '이 음역은 흉성(M1)과 두성(M2) 사이 전환이 일어나는 구간입니다. '
            '수치가 불안정한 것은 자연스러운 현상이에요. '
            '슬라이드 연습으로 이 구간을 부드럽게 이어주는 훈련을 권장합니다.',
  ),

  'uncertain_neutral_noisy': PatternMessage(  // fallback
    title: '불안정한 발성',
    oneLiner: '발성이 아직 안정되지 않았어요.',
    detail: '메커니즘이 명확하게 잡히지 않고 있습니다. '
            '워밍업이 부족하거나 처음 개발 중인 음역일 때 나타납니다. '
            '이 패턴이 특정 음역에서 반복되면 히트맵에 미발달 구간으로 표시됩니다.',
  ),
};
```

---

## 중간 점검 게이트

| 마일스톤 | 게이트 조건 |
|---|---|
| M4 완료 후 | 본인 녹음 5–10개 fixture 고정 → 이후 회귀 방지 |
| M5 완료 후 | 라벨 vs 본인 청감 비교 → 어긋나면 `thresholds.dart` 수치만 조정 |
| M9 완료 후 | 일주일 데이터 쌓이면 히트맵·추세로 차별점 검증 |

---

## P1 예정 (베타 단계, 지금 구현하지 않음)

- 전이 이벤트 자동 마킹 (슬라이드 중 레지스터 터진 지점)
- 두 녹음 비교 UI (오늘 vs 한 달 전)

## P2 예정 (일반 사용자 단계, 지금 구현하지 않음)

- 운동 카탈로그 확장 (립트릴, 스트로, 허밍 사이렌)
- 타겟 1개 정하고 그에 맞춘 UI/UX
- 패턴 분석문 → LLM 자연어 생성으로 업그레이드

---

## 첫 커밋 순서

```
1. M0: flutter create + 권한 설정 + 폴더 구조 생성
2. M1: 녹음 → WAV 저장 → 재생
   → 여기까지 첫 커밋
3. M2부터 마일스톤 단위로 분리 커밋
```
