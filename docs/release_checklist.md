# Release Checklist

P0(본인용)부터 공개 릴리스까지 작업 전수. 단계별 / 트랙별로 분리. 각 단계는 체크리스트 + 게이트.

세부 마일스톤 진행은 [roadmap.md](roadmap.md). 이 문서는 **로드맵 외에도 반드시 거쳐야 할 모든 트랙**을 모은 상위 목록.

---

## Phase 0 — P0 구현 (본인용 도구)

[roadmap.md](roadmap.md) M0–M10. 완료 시 본인 매일 사용 시작.

- [x] M0 셋업
- [x] M1 녹음
- [x] M2 DSP 기초
- [ ] M3 피치 (pYIN)
- [ ] M4 임상 지표 4종
- [ ] M5 메커니즘 분류기 + 운동별 score
- [ ] M6 DB + 분석 파이프라인
- [ ] M7 Claude API 코멘트
- [ ] M8 분석 결과 화면
- [ ] M9 음역대 × 메커니즘 히트맵
- [ ] M10 시계열 추세

**게이트**: P0 끝 → 본인 1주일 데일리 사용 → 차별점 검증 (히트맵에 G3 아래 발달이 보이는가)

---

## Phase 1 — 본인 캘리브레이션 & 데이터 축적

P0 코드 완성 후 본인 데이터로 검증·보정하는 단계. 1–2주.

- [ ] 매일 같은 운동 셋(슬라이드/지속음/메사) 녹음
- [ ] M5 게이트: 분류 라벨 vs 본인 청감 비교 → `thresholds.dart` 보정
- [ ] 보정 기록 `archive/calibration_log.md` 작성
- [ ] M4 게이트: fixture 5–10개 고정 → 회귀 테스트 추가
- [ ] LLM 코멘트 품질 체크 (Haiku vs Sonnet 비교 1회)
- [ ] 캐시 적중률 모니터링 (예상 80% 검증)
- [ ] 추세 그래프에 의미 있는 변화 보이는지 (1주일 후)

**게이트**: 본인이 "이 도구 없으면 못 살겠다" 느낌 → P1 진입

---

## Phase 2 — 베타 (P1 기능)

소수 베타 사용자 (친구 2–3명).

### P1 신규 기능
- [ ] 슬라이드 중 레지스터 전이 자동 마킹 (터진 지점)
- [ ] 두 녹음 비교 UI (오늘 vs 한 달 전 오버레이)
- [ ] 운동별 코멘트 분기 (sustain 어택 / messa 유지율 등)
- [ ] 비주얼 envelope 가이드 (메사 디 보체 piano-forte-piano)
- [ ] 캐시 데이터 export (CSV) — 패턴 분석용

### 베타 인프라
- [ ] 비공식 배포 (DMG 또는 zip)
- [ ] 피드백 채널 (Slack DM 또는 Google Form)
- [ ] 사용자 1명당 baseline 녹음 → 1주일 변화 비교 케이스 작성
- [ ] 자연어 코멘트가 베타 사용자에게도 의미 있는지 확인

**게이트**: 베타 사용자 1명 이상 "쓸만하다" 평가 → P2 진입 결정

---

## Phase 3 — Production Hardening

공개 전 반드시 해결해야 할 비기능 요구.

### 코드 품질
- [ ] 모든 `core/` 모듈 단위 테스트 커버리지 ≥80%
- [ ] integration 테스트 (녹음→분석→DB→화면 1 case)
- [ ] `flutter analyze` warning 0
- [ ] dart_code_metrics 또는 lint 룰 강화

### 에러 처리 / 로깅
- [ ] 마이크 권한 거부 / 디스크 풀 / API 실패 / DB 손상 케이스 명시 처리
- [ ] 사용자에게 보일 메시지 일관 패턴 (`SnackBar` / `Dialog`)
- [ ] 로컬 로그 파일 (`logger` 패키지 또는 자체) — 디버깅용
- [ ] Crash reporting (Sentry 또는 Crashlytics) — 옵트인

### 성능
- [ ] 분석 잡 Isolate 확인 (UI 60fps 유지)
- [ ] 녹음 5초 + 분석 합쳐 ≤10초 (benchmark)
- [ ] DB 쿼리 인덱스 검증 (히트맵·추세 화면 ≤500ms)
- [ ] 메모리 leak 체크 (DevTools)

### 접근성
- [ ] 색맹 대응 (메커니즘 색상 + 패턴/아이콘 병행)
- [ ] VoiceOver / TalkBack 라벨
- [ ] 동적 폰트 크기

### i18n 활성화 ([decisions/0006](decisions/0006-i18n-design.md))
- [ ] `flutter_localizations` + `intl` 추가
- [ ] `lib/l10n/app_{en,ko,ja}.arb` 작성
- [ ] 코드의 하드코딩 문자열 전부 ARB 키로
- [ ] `MaterialApp.localizationsDelegates` 설정
- [ ] macOS `InfoPlist.strings` 로케일별 분리
- [ ] 베이스라인 = en

---

## Phase 4 — Monetization

광고 + (선택) 인앱결제.

### 광고
- [ ] AdMob 또는 AppLovin SDK 통합
- [ ] 배너 (분석 화면 / 히트맵 / 추세)
- [ ] interstitial (화면 전환 시 30% 확률 random)
- [ ] 광고 ID 계정 발급 + 정책 설정
- [ ] 광고 vs UX 균형 검증 (어느 화면은 광고 끄기)
- [ ] 광고 SDK 권한 / GDPR 동의 화면 (EU 사용자용)

### LLM 비용 관리
- [ ] API 키 서버 프록시 (앱 직접 호출 X — 키 노출 위험)
- [ ] 호출 rate limit (사용자당 분당 5회 등)
- [ ] DB 캐시 적중률 모니터링 메트릭

### (선택) 광고 제거 IAP
- [ ] StoreKit / Google Play Billing 통합
- [ ] 가격 책정 (월 $1–2 / lifetime $10)

---

## Phase 5 — 모바일 빌드 (iOS / Android)

macOS 우선이지만 P2는 모바일이 본 무대.

### iOS
- [ ] Apple Developer Program 가입 (개인 $99/년)
- [ ] Bundle ID 결정 (`co.byeongjun.voice_lab`)
- [ ] 권한 설정 (`Info.plist` `NSMicrophoneUsageDescription`)
- [ ] iPad 지원 여부 결정
- [ ] 다크모드 / Dynamic Type 검증
- [ ] iOS 시뮬레이터 + 실기 테스트 (마이크는 실기만)

### Android
- [ ] Bundle ID 동일 (`co.byeongjun.voice_lab`)
- [ ] `RECORD_AUDIO` permission + 런타임 요청
- [ ] minSdkVersion 결정 (24+ 권장)
- [ ] keystore 생성·관리 (분실 시 앱 업데이트 불가)
- [ ] Android 에뮬레이터 + 실기 테스트
- [ ] Material You 대응 여부

### 공통
- [ ] 화면 크기 대응 (작은 폰 / 태블릿)
- [ ] 백그라운드 / 인터럽트 (전화·다른 앱 마이크 점유) 처리

---

## Phase 6 — 스토어 자산

각 스토어용 이미지·문구.

- [ ] 앱 아이콘 (1024×1024 master, 각 사이즈 자동)
- [ ] 스플래시 / 런치 이미지
- [ ] 스크린샷 (App Store: 6.7" / 6.5" / 5.5", Google Play: 폰/태블릿)
- [ ] 프로모션 영상 (선택, 30초)
- [ ] 앱 이름 (영어/한국어/일본어)
- [ ] 짧은 설명 (1줄)
- [ ] 긴 설명 (4000자 이하)
- [ ] 키워드 (App Store)
- [ ] 카테고리 (Music / Health & Fitness 검토)
- [ ] 콘텐츠 등급 (4+ 예상)

---

## Phase 7 — Legal / Compliance

### 필수 문서
- [ ] Privacy Policy (URL 호스팅)
- [ ] Terms of Service
- [ ] 한국어/일본어/영어 3종

### 개인정보
- [ ] 수집 데이터 명세 (녹음·수치·디바이스 ID)
- [ ] 저장 위치 (온디바이스 / Claude API 전송분 — 수치만)
- [ ] 보관 기간
- [ ] 사용자 삭제 요청 처리 (DB wipe + recordings 폴더 삭제)
- [ ] GDPR (EU 사용자) — 동의 화면, 데이터 export
- [ ] CCPA (캘리포니아) — opt-out
- [ ] 한국 개인정보보호법 — 처리방침 표시
- [ ] 일본 개인情報保護法 — 동등

### 스토어 정책
- [ ] App Store Review Guidelines 점검 (4.0 음성 녹음 / 5.1 프라이버시)
- [ ] Google Play Policies 점검 (Sensitive Permissions / Recording)
- [ ] 의료기기 분류 회피 — "보조 도구" 명시, 진단·치료 표현 금지
- [ ] Apple Privacy Nutrition Label 작성
- [ ] Google Play Data Safety form 작성

### 광고
- [ ] AdMob 정책 준수 (아동 대상 / 부적절 콘텐츠 X)
- [ ] IDFA / GAID 사용 명시
- [ ] App Tracking Transparency 다이얼로그 (iOS 14.5+)

---

## Phase 8 — Pre-launch

### 베타 트랙
- [ ] TestFlight 설정 (iOS) — 100명까지 internal
- [ ] Google Play Internal Testing — 100명
- [ ] 1주일 베타 → 크래시 0 확인
- [ ] 베타 피드백 반영

### 빌드 / CI
- [ ] GitHub Actions: PR 시 `flutter analyze` + `flutter test`
- [ ] 릴리스 빌드 자동화 (fastlane 검토)
- [ ] 버전 / 빌드 번호 관리 (`pubspec.yaml`)

### Smoke
- [ ] 신규 사용자 첫 실행 → 녹음 → 분석 → 코멘트 끝까지 성공
- [ ] 오프라인 모드 (LLM 실패해도 앱 동작)
- [ ] 마이크 거부 후 재요청 플로우
- [ ] DB 마이그레이션 테스트 (스키마 v1 → v2 가정)

---

## Phase 9 — Launch

- [ ] App Store Connect 제출
- [ ] Google Play Console 제출 (production 트랙)
- [ ] 심사 통과 → 양 스토어 동시 공개일 정함
- [ ] 랜딩 페이지 공개 (간단한 1페이지 사이트)
- [ ] SNS / 보컬 커뮤니티 공유 (Reddit r/singing, Twitter)
- [ ] 첫 24시간 모니터링 (크래시·리뷰)
- [ ] 첫 1주 사용자 분석 → 다음 업데이트 우선순위

---

## 트랙 외 — 운영

릴리스 후 지속:

- [ ] LLM API 키 로테이션 정책
- [ ] 광고 매출 / API 비용 대시보드
- [ ] 사용자 리뷰 모니터링 (Sensor Tower 또는 수동)
- [ ] 분기별 임계값 재보정 검토 (사용자 데이터 누적 시)
- [ ] Claude 모델 마이그레이션 정책 (Haiku 4.5 → 4.x 자동 추종 vs 고정)

---

## 의도적으로 안 다루는 것

- 자체 딥러닝 모델 ([decisions/0005](decisions/0005-no-deep-learning.md))
- 백엔드 데이터 동기화 / 멀티 디바이스 / 계정 — 온디바이스 약속
- 소셜 / 공유 / 리더보드 — 차별점 흐림
- 가창력 채점 게임화 — 차별점 흐림
