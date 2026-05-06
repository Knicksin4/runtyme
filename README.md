# Runtyme

A native iOS running app built with SwiftUI. Track runs with GPS, view your history, and compete on a weekly leaderboard.

## Requirements

- Xcode 15+
- iOS 17+ device or simulator
- Apple Developer account (free tier works for local testing; paid required for TestFlight)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) to generate the `.xcodeproj`

## Quick Start

### 1. Generate the Xcode project

```bash
brew install xcodegen   # if not already installed
cd /path/to/runtyme
xcodegen generate
```

This reads `project.yml` and produces `Runtyme.xcodeproj`.

### 2. Open in Xcode

```bash
open Runtyme.xcodeproj
```

### 3. Required Xcode capabilities (manual step)

Select the **Runtyme** target → **Signing & Capabilities** tab, then click **+ Capability** and add:

| Capability | Why |
|---|---|
| **HealthKit** | Saves completed runs to Apple Health |
| **Background Modes → Location updates** | Keeps GPS running when screen is locked |

Xcode will merge the entitlement keys into `Runtyme/Runtyme.entitlements` automatically.

### 4. Set your Team ID

In `project.yml`, replace `DEVELOPMENT_TEAM: ""` with your 10-character Team ID (found at developer.apple.com → Membership).

Or set it inside Xcode: target → Signing & Capabilities → Team.

### 5. Build & Run

Select a real device (GPS tracking requires hardware). Hit **⌘R**.

---

## Required Info.plist keys

All keys are already in `Runtyme/Info.plist`:

| Key | Purpose |
|---|---|
| `NSLocationAlwaysAndWhenInUseUsageDescription` | Required for always-on location prompt |
| `NSLocationAlwaysUsageDescription` | iOS 10 fallback |
| `NSLocationWhenInUseUsageDescription` | Shown in permission dialog |
| `NSHealthUpdateUsageDescription` | HealthKit write permission |
| `NSHealthShareUsageDescription` | HealthKit read permission |
| `UIBackgroundModes: location` | Keeps location running in background |

---

## Testing Run Tracking

**On a real device (recommended):**
1. Launch the app and grant Location (select "Always Allow") and Health permissions
2. Tap **Start Run** on the Home screen
3. Walk or run — GPS points accumulate, distance/pace update live
4. Lock your screen — tracking continues in the background
5. Unlock, tap **Finish** → Review summary → tap **Save Run**
6. The run appears in History, Profile stats, and the Leaderboard

**On Simulator:**
GPS data can be simulated via Xcode → Debug menu → Simulate Location → choose a route (e.g. "City Bicycle Ride"). Distance/pace will update but background location is limited in Simulator.

---

## Project Structure

```
Runtyme/
├── App/
│   ├── RuntymeApp.swift          Entry point (@main)
│   ├── AppState.swift            Global app state (onboarding, units)
│   └── RootView.swift            Onboarding gate
├── Models/
│   ├── Run.swift                 Core run model + formatting helpers
│   ├── RoutePoint.swift          GPS coordinate model
│   ├── UserProfile.swift         User profile
│   └── LeaderboardEntry.swift    Leaderboard row model
├── Services/
│   ├── LocationManager.swift     CLLocationManager wrapper + GPS filtering
│   ├── RunTrackingService.swift  Run state machine (start/pause/resume/finish)
│   ├── HealthKitManager.swift    HKWorkout save + permission management
│   ├── PersistenceManager.swift  UserDefaults-backed local storage
│   └── LeaderboardProvider.swift Mock leaderboard data (swap for API)
├── ViewModels/                   One VM per screen
├── Views/
│   ├── Onboarding/
│   ├── Home/
│   ├── ActiveRun/
│   ├── RunSummary/
│   ├── RunHistory/
│   ├── RunDetail/
│   ├── Profile/
│   ├── Leaderboard/
│   ├── Settings/
│   └── Components/               MetricCard, RunCard, RouteMapView, CTAButton
└── Resources/
    └── Assets.xcassets/
```

---

## Adding a Real Backend

The app is structured for easy backend integration:

- **Leaderboard**: Replace `LeaderboardProvider.fetchEntries()` with an async URLSession call. The `LeaderboardViewModel` already calls it asynchronously.
- **Run sync**: Add a `RunAPIService` and call it after `PersistenceManager.saveRun()` in `RunSummaryViewModel`.
- **Auth**: Add an auth service and store tokens in Keychain. Gate `MainTabView` on auth status alongside `hasCompletedOnboarding`.

---

## Known MVP Limitations

- **Leaderboard is local/mock** — no server, no real friends. Scores reset when the app is reinstalled.
- **Persistence is UserDefaults** — suitable for MVP, not for large run histories. Migrate to SwiftData or Core Data for v1.1.
- **No sign-in** — username is stored locally only.
- **HealthKit route attachment** — the `HKWorkoutRouteBuilder` GPS polyline save is stubbed with a TODO comment in `HealthKitManager.swift`. The workout itself (distance, duration, start/end time) is saved correctly.
- **No splits on Simulator** — splits require real GPS movement data.
- **Background location on Simulator** — limited; test on device for accurate background tracking behavior.
