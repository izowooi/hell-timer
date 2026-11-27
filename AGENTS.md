# L2 AGENTS.md — hell-timer

Diablo 4 월드 이벤트(지옥물결·군단·월드보스) 타이머 앱. 상위 L1 `/Users/izowooi/git/AGENTS.md`를 따른다.

## 구조

| 경로 | 내용 | 세부 지침 |
|------|------|-----------|
| `xcode-proj/helltimer/` | iOS 앱 + 위젯 (SwiftUI, WidgetKit) | [AGENTS.md](xcode-proj/helltimer/AGENTS.md) |
| `android-proj/` | Android 앱 + 위젯 (Kotlin, Compose, Glance) | 없음 — `README.md` 참고 |
| `python-proj/` | 스토어 스크린샷 리사이즈 스크립트 | 없음 |

## 공통 규칙

- 이벤트 시간은 서버 없이 앱에서 계산한다. 간격·기준 시각은 iOS `EventSchedule.swift`와 Android calculator 두 곳에만 있으며, 시즌 패치로 바뀌면 두 플랫폼과 테스트를 함께 고친다. 기준 값은 helltides.com에서 확인한다.
- iOS TestFlight 업로드는 L1 "공용 도구 인덱스"의 도구를 쓰고, 이 앱 전용 옵션은 iOS `AGENTS.md`의 "TestFlight" 절을 따른다.
- `firebase-debug.log`, `.claude/settings.local.json`, `android-proj/.idea/` 변경은 사용자 로컬 상태이므로 커밋하지 않는다.
