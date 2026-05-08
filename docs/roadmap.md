# Roadmap

풀타임 기준 ~2.5주.

## P0 — 본인용 도구 v1

### M0. 프로젝트 셋업 ✅
- Flutter 3.41.9, macOS desktop enable
- 의존성 추가, 권한 설정, 폴더 구조
- `flutter build macos --debug` 성공

### M1. 녹음 → WAV 저장 (1일)
- `data/audio/wav_writer.dart` (16-bit PCM mono 48kHz)
- `features/record`: 운동 드롭다운 + 가이드 톤 재생 + REC + 자동 종료
- 각 운동 프로토콜은 [specs/exercises.md](specs/exercises.md) 참조
- ✅ 녹음 → 파일 저장 → 재생 성공
- 수동 확인: [qa/m1.md](qa/m1.md)

### M2. DSP 기초 + 단위 테스트 (2일) ✅
- `core/dsp/`: window(Hann), stft(1024/256), cepstrum, autocorr
- 사인파 단위 테스트
- ✅ `flutter test` 통과
- 검증: [qa/m2.md](qa/m2.md)

### M3. 피치 추출 (1.5일)
- `core/pitch/pyin.dart` (raw YIN 우선)
- 80–800Hz, voiced flag
- ✅ 사인파 + 본인 녹음 F0 합리적

### M4. 임상 지표 4종 (3일)
- cpp / h1h2 / spectral_tilt / hnr
- 각각 단위 테스트
- ✅ 프레임별 4지표 시계열 출력

**게이트**: 본인 녹음 5–10개 fixture 고정 → 회귀 방지

### M5. 메커니즘 분류기 + 운동별 score (2일)
- 분류 로직: [specs/classifier.md](specs/classifier.md)
- 운동별 score: [specs/exercises.md](specs/exercises.md)
- ✅ 프레임별 라벨 + 세션별 score JSON

**게이트**: 라벨 vs 본인 청감 비교 → 어긋나면 `thresholds.dart`만 조정

### M6. DB + 분석 파이프라인 (1.5일)
- drift schema: [specs/database.md](specs/database.md)
- 분석 잡: WAV → 지표 → 분류 → score → DB (Isolate)
- ✅ 녹음 후 자동 분석·DB 적재

### M7. Claude API 코멘트 (1일)
- 구현: [specs/llm_commentary.md](specs/llm_commentary.md)
- request_builder, score_bucketizer, claude_client, DB 캐시
- ✅ 분석 직후 자연어 코멘트 표시

### M8. 분석 결과 화면 (1일)
- 패턴 카드 (코멘트) → 평균 지표 카드 → 펼치면 raw + F0 타임라인
- ✅ 녹음 직후 detail 이동

### M9. 음역대 × 메커니즘 히트맵 (1일)
- X: 반음 C2–C6, Y: 날짜, 셀 색: 우세 메커니즘
- `CustomPaint` 직접
- ✅ G3 아래 분포 시각 확인

### M10. 시계열 추세 (1일)
- 운동별 평균 CPP / HNR line chart
- ✅ 매일 측정 시작 가능

**게이트**: 일주일 데이터 쌓이면 히트맵·추세로 차별점 검증

## P1 — 베타 단계

- 전이 이벤트 자동 마킹 (슬라이드 중 레지스터 터진 지점)
- 두 녹음 비교 UI (오늘 vs 한 달 전)
- 친구 2–3명 베타 테스트

## P2 — 일반 사용자 단계

- 운동 카탈로그 확장 (립트릴, 스트로, 허밍 사이렌)
- 타겟 1개 결정 → 그에 맞춘 UI/카피
- iOS/Android 빌드
- 광고 SDK 통합 (배너 + interstitial)
