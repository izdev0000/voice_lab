# 발성연습앱 아이디어 정리

## 배경 / 출발점
- 본인 발성 연습 케이스에서 출발
  - 말소리 fry 베이스 → 노래는 두성/팔세토만 사용 (B3-D5)
  - G3 아래 흉성/모달 영역이 비어있다가 새로 여는 중
  - AI 대화로 자가 분석하며 진행 중 (음성치료 표준 프로토콜과 거의 동일)
- 본인 추적 도구로 시작 → 일반 사용자용 앱으로 확장 가능
---

## 핵심 차별화 포인트

기존 시중 앱들(Vocal Pitch Monitor, Singscope, Sing Sharp 등)은 대부분 **피치 추적만** 함.
음정 맞췄나 틀렸나 수준.

**차별점: 발성 메커니즘 차원의 피드백**
- 성대 접촉 질
- 압착 vs 호흡성 vs 모달
- 두성/믹스/흉성 메커니즘 구별
- CPP, spectral tilt 같은 임상 지표를 일반 사용자용으로 번역
---

## 기술 스택

### 분석 라이브러리 (프로토타입)
- **Parselmouth (Praat 파이썬 래퍼)**: 임상 표준 지표 — jitter, shimmer, HNR, CPP, formants
- **librosa**: 스펙트로그램, 일반 신호처리, pYIN 피치
- **CREPE / SPICE**: 딥러닝 기반 정밀 피치 추적
### 핵심 측정값
- **CPP (Cepstral Peak Prominence)**: 음성 명료도, 호흡성/압착 구별
- **Spectral tilt / H1-H2**: 성대 접촉 강도 → TA 동원 정도
- **Jitter, Shimmer**: 주기성 안정도
- **F0 contour**: 슬라이드 매끄러움, 비브라토 규칙성
- **Formant tracking**: 모음 명료도, 후두 위치 간접 추정
### 종합 지표
- **AVQI (Acoustic Voice Quality Index)**: 여러 지표 조합한 단일 음성 질 점수 (임상에서 치료 전후 비교용)
---

## 모바일 구현 시 고민

### 플랫폼
- 모바일 네이티브가 답 (웹은 마이크 권한, 지연시간, 백그라운드 처리 약함)
- React Native + 네이티브 모듈 / Flutter / Swift·Kotlin 네이티브
### 분석 위치
- **온디바이스 우선**: 프라이버시 + 지연시간 우위
- Praat/Parselmouth는 모바일 안 됨 → 핵심 알고리즘 직접 구현 또는 TF Lite 포팅
- CPP 같은 건 알고리즘 단순해서 직접 구현 가능
- "녹음은 폰에서만 처리" 자체가 신뢰 요소
### 데이터
- 분석용 wav 무손실, 보관용은 별도 압축
- exercise 단위로 태깅 (슬라이드/메사 디 보체/허밍 사이렌 등)
- 시계열 추세가 핵심 — 같은 운동 수치를 시간축에 올려 변화 추적
---

## UX / 피드백 설계

### 수치 → 직관 번역 레이어가 핵심
- "CPP 18.3dB" 같은 raw 수치는 일반 사용자에게 무의미
- "접촉이 명료함" / "공기가 새고 있음" / "너무 압착됨" 같은 자연어 변환
- 이 레이어가 도메인 지식 들어가는 부분
### 연습 모드 (시중 앱과 차별)
- 단순 음정 매칭 게임 X
- 발성 발달에 의미 있는 운동들:
  - 슬라이드 매끄러움 (위→아래)
  - 메사 디 보체 (한 음 유지하며 크레센도/디크레센도)
  - 음정 흔들기 안정도
  - 허밍 사이렌 (SOVT)
  - 립트릴, 스트로 포닉스
- 운동 카탈로그 자체가 차별점
### 시각화
- 시계열 추세 대시보드 (Streamlit, Plotly Dash — 프로토타입용)
- 두 녹음 비교 모드 (오늘 vs 한 달 전)
- 특정 음정 구간 잘라서 분석
- 자동 이벤트 감지 (슬라이드 중 "터진" 지점, "압착된" 지점 마킹)
- AI 코멘트 (수치 패턴 → LLM 자연어 피드백)
### 함정
- 수치 추적이 목표가 되는 함정 주의
- 수치는 본인 감각 보조용. "오늘 좋았다"가 1차, 수치는 못 들은 거 잡아내는 용도
---

## 타겟 옵션

| 타겟 | 시장 | 경쟁 | 기술 난이도 | 비고 |
|------|------|------|------|------|
| 음치 교정 | 큼 | 많음 | 단순 (피치 매칭) | 차별화 어려움 |
| 노래 잘하기 | 큼 | 많음 | 중간 | 차별화 어려움 |
| 발성 문제 (본인 케이스) | 작음 | 적음 | 높음 | 충성도 높음 |
| 음성치료 보조 | 임상 | 적음 | 높음 | 의료기기 분류 이슈 가능, "보조 도구" 포지셔닝 필요 |
| 트랜지션 보이스 (MTF/FTM) | 작음 | 적음 | 중간 | 명확한 니즈, 활발한 커뮤니티 |

→ 하나만 정해야 함. UI/카피가 다 달라짐.

---

## MVP 로드맵

1. **본인용 도구 먼저** (Parselmouth + librosa + CREPE 파이프라인)
   - 매일 같은 운동 녹음 → 수치 추적 → 추세 그래프
2. **친구 2-3명 베타 테스트**
   - 어떤 피드백이 실제로 이해되는지 확인
3. **일반 사용자용 모바일 앱**
   - 타겟 1개 정하고 그에 맞춘 UI/UX
---

## 참고 앱 (분석용)

- **Vanido**: 보컬 트레이닝, 게임화 잘 됨
- **SingTrue**: 음치 교정, 스텝 구조 좋음
- **Voice Tools**: 임상용, 지표 충실 (UI는 별로)
- **Christella VoiceUp**: 트랜지션용, 타겟 명확한 좋은 예
- **VoceVista, Sing&See**: 보컬 트레이닝용 데스크톱 (유료, 결국 위 알고리즘들 시각화)
→ 써보면서 "왜 내 발성 문제엔 안 맞는지" 정리하면 차별화 지점 명확해짐

---

## MVP 스코프 (확정)

미니멀 v1 = **본인용 도구**. 아래 P0 3개만 만든다.

### P0 (v1 전체)
1. **메커니즘 3분류 엔진** (압착 / 모달 / 호흡성)
   - 입력: CPP + H1-H2 + spectral tilt + HNR
   - 출력: 3축 좌표 + 라벨
   - 차별점의 심장
2. **음역대 × 메커니즘 히트맵**
   - 어느 음정에서 어떤 메커니즘으로 내고 있는지
   - 본인 "G3 아래 비어있음"을 객관화
3. **운동 3개 시계열 추적**
   - 슬라이드 / 지속음 / 메사 디 보체
   - 같은 운동을 시간축에 올려 변화 추적

### P1 (베타 단계)
- 전이 이벤트 자동 마킹 (터진 지점, 압착 지점)
- 자연어 룰북 v0

### P2 (일반 사용자 단계)
- 운동 카탈로그 확장 (립트릴, 스트로, 허밍 사이렌)
- 두 녹음 비교 UI

### 의도적으로 안 만드는 것
- 음정 맞추기 게임
- 점수/배지/리더보드
- 카라오케/노래 따라부르기

---

## 결정 사항

- [x] 메커니즘 3분류 임계값: **문헌값으로 시작** (라벨 어긋나면 본인 데이터로 보정)
- [x] 기술 스택: **Flutter, macOS desktop 우선** (코드 그대로 iOS/Android 이식)
- [x] Phase 0 (Python 검증) 스킵, 바로 Flutter 구현 진입

---

## 기술 스택 (확정)

| 영역 | 선택 |
|---|---|
| 녹음 | `record` (16-bit PCM mono, 48kHz WAV) |
| 재생 | `just_audio` |
| FFT | `fftea` |
| 피치 | pYIN을 Dart로 직접 구현 |
| 임상 지표 | Dart로 직접 구현 (CPP / H1-H2 / spectral tilt / HNR) |
| DB | `drift` (SQLite) |
| 차트 | `fl_chart` (시계열) + `CustomPaint` (히트맵) |
| 상태 | `flutter_riverpod` |
| 라우팅 | `go_router` |
| 무거운 연산 | `Isolate` |

### 폴더 구조
```
lib/
  core/
    dsp/         # FFT, cepstrum, autocorrelation, window
    metrics/     # cpp.dart, h1h2.dart, spectral_tilt.dart, hnr.dart
    pitch/       # pyin.dart
    classifier/  # mechanism_classifier.dart (문헌 임계값)
  data/
    db/          # drift schema
    audio/       # WAV io
  features/
    record/
    analysis/
    heatmap/
    trends/
  app.dart
```

### 의도적으로 안 쓰는 것
- 백엔드/서버, Firebase/계정 (온디바이스 처리)
- CREPE/SPICE TFLite (pYIN으로 시작, 부족하면 추가)
- C++/FFI (Dart perf 측정 후 필요시)

### macOS 권한 셋업
- `Info.plist`: `NSMicrophoneUsageDescription`
- `DebugProfile.entitlements` + `Release.entitlements`: `com.apple.security.device.audio-input`

---

## 실장 마일스톤 (풀타임 ~2.5주)

### M0. 프로젝트 셋업 (반나절)
- `flutter create` + macOS desktop 활성화
- 권한 설정, 의존성 추가, 폴더 구조 생성
- ✅ 빈 앱이 macOS에서 빌드·실행

### M1. 녹음 → WAV 저장 (1일)
- `data/audio/wav_writer.dart` (16-bit PCM mono 48kHz)
- `features/record`: 운동 드롭다운 + REC/STOP, 재생 확인
- ✅ 녹음 → 파일 저장 → 재생 성공

### M2. DSP 기초 + 단위 테스트 (2일)
- `core/dsp/`: window(Hann), stft(1024/256), cepstrum, autocorr
- 사인파 단위 테스트
- ✅ `flutter test` 통과

### M3. 피치 추출 (1.5일)
- `core/pitch/pyin.dart` (raw YIN 우선, HMM smoothing 후순위)
- 80–800Hz 탐색, voiced flag
- ✅ 사인파 + 본인 녹음 F0 합리적

### M4. 임상 지표 4종 (3일)
- `cpp.dart`: 캡스트럼 1–15ms 피크 prominence
- `h1h2.dart`: F0 기반 H1/H2 amplitude (dB)
- `spectral_tilt.dart`: 0–5kHz 로그 스펙트럼 회귀 기울기
- `hnr.dart`: autocorrelation 기반
- 각각 단위 테스트 + 본인 녹음 sanity check
- ✅ 프레임별 4지표 시계열

### M5. 메커니즘 분류기 (1일)
- 문헌 임계값 테이블 → `{ pressed, modal, breathy }` 라벨 + 3축 좌표
- 임계값 상수 파일 분리 (보정 쉽게)
- ✅ 프레임별 라벨

### M6. DB + 분석 파이프라인 (1.5일)
- drift schema:
  - `sessions(id, exercise, startedAt, durationMs, wavPath, sampleRate)`
  - `frames(sessionId, tMs, f0, cpp, h1h2, tilt, hnr, label, voiced)`
  - `aggregates(sessionId, exercise, ...summary)`
- 분석 잡: WAV → STFT → 피치 → 지표 → 분류 → DB (Isolate)
- 운동 3개 메타: 슬라이드 / 지속음 / 메사 디 보체
- ✅ 녹음 후 자동 분석·적재

### M7. 분석 결과 화면 (1.5일)
- 타임라인: F0 라인 + 배경색 = 메커니즘 라벨
- 평균 지표 카드 + 자연어 1줄
- ✅ 녹음 직후 detail 이동

### M8. 음역대 × 메커니즘 히트맵 (1일)
- X: 반음 단위 (C2–C6), Y: 운동/시간, 셀 색: 우세 메커니즘
- `CustomPaint` 직접 그림
- ✅ G3 아래 분포 시각 확인

### M9. 시계열 추세 (1일)
- 운동 × 지표 line chart (`fl_chart`)
- 날짜 필터, 운동별 비교
- ✅ 매일 측정 시작 가능

## 중간 점검 게이트
- **M4 끝**: 본인 녹음 5–10개 fixture로 고정 (회귀 방지)
- **M5 끝**: 라벨링 vs 본인 청감 비교. 어긋나면 임계값 1차 보정
- **M9 끝**: 일주일 데이터 쌓이면 차별점 검증

## 첫 커밋 단위
M0 + M1 (녹음 → 파일 저장)이 기반. M2부터 마일스톤 단위로 분리.
