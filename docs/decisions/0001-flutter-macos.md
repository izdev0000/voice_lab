# 0001. Flutter, macOS desktop 우선

**Status**: Accepted (2026-05-08)

## Context

본인용 발성 추적 도구로 시작. 추후 iOS/Android 이식 필요. 분석은 온디바이스 처리(차별점이자 신뢰 요소).

선택지:
- React Native + 네이티브 모듈
- Flutter
- Swift / Kotlin 네이티브

## Decision

**Flutter 채택, macOS desktop을 1차 타겟.**

## Consequences

- macOS desktop으로 빠른 반복 (폰 deploy 사이클 회피)
- 같은 코드베이스로 iOS/Android 이식 (P2)
- Praat/Parselmouth는 모바일/Flutter에서 직접 사용 불가 → 알고리즘 Dart로 직접 구현
- macOS 권한 설정 (Info.plist + entitlements 2종) 필요
