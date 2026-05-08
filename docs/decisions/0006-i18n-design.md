# 0006. i18n 설계 — 영어 베이스라인, 활성화는 P2+

**Status**: Designed (2026-05-08), not yet activated

## Context

- 본인용 도구 P0 단계엔 i18n 불필요
- 일반 사용자 확장 시 한국어/일본어/영어가 1차 타겟 (개발자 거주지·언어, 음성치료 시장)
- 나중에 도입 시 마이그레이션 비용 최소화하려면 처음부터 코드를 단일 베이스라인 언어로 짜는 것이 유리

## Decision

- **i18n 스택**: `flutter_localizations` + `intl` + ARB (Flutter 공식)
- **베이스라인**: **English** (`app_en.arb`가 template)
- **지원 로케일**: `en` (baseline) / `ko` / `ja`
- **파일 위치**: `lib/l10n/app_<locale>.arb`
- **생성 클래스**: `AppLocalizations`
- **활성화 시점**: P2+ (일반 사용자 단계 진입 시)
- **현재 코드의 한국어 문자열은 임시 placeholder.** 활성화 시 ARB 키로 이동.

## Consequences

- 코드 신규 작성 시 사용자에게 보이는 문자열은 가능하면 **영어로 작성** (이후 ko/ja ARB로 번역 추가)
- 식별자(클래스/메서드/변수)는 영어 (이미 그렇게 하고 있음)
- macOS `Info.plist`의 `NSMicrophoneUsageDescription`은 P2 활성화 시 `macos/Runner/<locale>.lproj/InfoPlist.strings`로 분리
- Exercise 라벨 같은 enum 내장 문자열은 i18n 활성화 시 별도 lookup 함수로 분리 (enum 자체는 const라 직접 변경 불가)
- 활성화 작업: 패키지 추가 → `l10n.yaml` → 3개 ARB 파일 → `MaterialApp.localizationsDelegates` 설정 → 코드의 하드코딩 문자열 전부 `AppLocalizations.of(context).<key>`로 치환
