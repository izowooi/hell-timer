# AGENTS.md — helltimer (iOS)

Follows the parent `hell-timer/AGENTS.md` (L2) and `/Users/izowooi/git/AGENTS.md` (L1).

## Project Overview

Hell Timer is a native iOS app for tracking Diablo 4 world events (Helltide, Legion, World Boss) with WidgetKit integration and push notifications. The app calculates event times 100% locally without server dependency.

## Build Commands

Build and run via Xcode:
- Open `helltimer.xcodeproj` in Xcode
- Select the `helltimer` scheme for the main app
- Select `HellTimerWidgetExtension` scheme to build/test the widget
- Use `Cmd+B` to build, `Cmd+R` to run
- Use `Cmd+U` to run all tests

Run tests from command line:
```bash
xcodebuild test -project helltimer.xcodeproj -scheme helltimer -destination 'platform=iOS Simulator,name=iPhone 17' CODE_SIGNING_ALLOWED=NO
```

## Architecture

**Pattern:** MVVM with Clean Architecture layers

**Targets:**
- `helltimer` - Main iOS app (iOS 26.0+)
- `HellTimerWidgetExtension` - Home screen widgets (Small/Medium/Large)
- `helltimerTests` - Unit tests (Swift Testing framework)
- `helltimerUITests` - UI tests

**Layer Structure:**
```
Core/
├── Models/         # GameEvent, EventType, UserSettings
├── Services/       # EventCalculators, NotificationManager, SharedDataManager
└── Repositories/   # SettingsRepository

Features/
├── Dashboard/      # Main screen (DashboardView, DashboardViewModel, EventCardView)
└── Settings/       # Notification settings
```

**Key Singletons:**
- `HelltideCalculator.shared`, `LegionCalculator.shared`, `WorldBossCalculator.shared`
- `SettingsRepository.shared`, `NotificationManager.shared`

## Event Calculation Logic

All schedule constants and formulas live in **one file**: `helltimer/Core/Services/EventCalculators/EventSchedule.swift`.
It is compiled into both the app and the widget extension (widget membership exception in `project.pbxproj`).
Never copy an interval or anchor anywhere else — a stale copy in the widget once kept showing the old 105-minute World Boss cycle.
The `*Calculator` singletons are thin wrappers that turn `EventSchedule` results into `GameEvent` models.

Everything is pure Unix-time arithmetic (no device timezone):

1. **Helltide** - starts every UTC hour, active 55 min, 5 min break
2. **Legion** - anchor 1200s, interval 25 min / 1500s, shown as active for 4 min
3. **WorldBoss** - anchor 1767702600, interval 210 min / 12600s

```
next = anchor + (floor((now - anchor) / interval) + 1) * interval   // strictly after `now`
```

Values were checked against helltides.com on 2026-11-26; `ReferenceScheduleTests` pins real timestamps from that capture.
If a season patch shifts the schedule, update `EventSchedule` and those tests together.

## App-Widget Data Sharing

App Group `group.com.izowooi.helltimer` shares user settings only. No event data is passed:
the widget computes times itself from `EventSchedule`, and the app just calls `SharedDataManager.reloadWidgets()` on scene phase changes.

## Widget Timeline

One entry per state change (helltide start/end, legion start, world boss start) for the next 12 hours.
Countdowns are rendered with `Text(timerInterval:)`, so they tick every second without extra entries.

## Testing

Swift Testing (`@Test`), not XCTest. `helltimerTests` is wired into the shared `helltimer` scheme, so the command above works from the CLI.

## Signing

Manual signing. Debug/Release builds use `helltimer_development` / `helltimer_widget_development`; App Store export uses `helltimer_release` / `helltimer_widget_release` (renewed 2026-11-27, expire 2027-08-23).
If profiles are missing locally: Xcode → Settings → Apple Accounts → Download Manual Profiles.

## TestFlight

Use the shared uploader from the L1 tool index. Manual signing needs `ExportOptions-AppStore.plist` (bundle ID → store profile map);
without it export fails with "requires a provisioning profile with the App Groups feature".
Build numbers are sequential integers: bump `CURRENT_PROJECT_VERSION` in `project.pbxproj` and pass the same value.
Export compliance is answered in the build (`INFOPLIST_KEY_ITSAppUsesNonExemptEncryption = NO`; the app has no networking or custom crypto). Revisit it if encryption is ever added.

```bash
TESTFLIGHT_BUILD_NUMBER=<n> TESTFLIGHT_TEAM_ID=RFQ2JUE4LX \
TESTFLIGHT_EXPORT_OPTIONS=xcode-proj/helltimer/ExportOptions-AppStore.plist \
~/git/tools/testflight-upload/upload.sh xcode-proj/helltimer/helltimer.xcodeproj helltimer
```

## Native Only

No external dependencies - pure Apple frameworks: SwiftUI, WidgetKit, Combine, UserNotifications.
