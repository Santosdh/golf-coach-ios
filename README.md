# Golf Coach

Golf Coach is a native iPhone app for logging rounds, reviewing scoring stats, and tracking an **unofficial** handicap. Milestone 1 is local-only: SwiftUI, SwiftData, and Swift Charts, with no iCloud or CloudKit.

The scoring and handicap math lives in the `GolfCore` Swift package so it can be unit-tested without the app target.

## Requirements

- macOS with Xcode 15 or later (iOS 17 SDK or newer)
- iPhone running iOS 17 or later
- A free Apple ID is enough to run on your own device

## Open, build, and run

1. Clone this repository.
2. Open `GolfCoach.xcodeproj` in Xcode.
3. Select the **GolfCoach** target → **Signing & Capabilities**.
4. Check **Automatically manage signing**.
5. Choose your **Personal Team** (free Apple ID).
6. If Xcode reports a bundle identifier conflict, change `PRODUCT_BUNDLE_IDENTIFIER` from the placeholder `com.example.golfcoach` to something unique, such as `com.yourname.golfcoach`. The same value is in `project.yml` if you regenerate the project.
7. Connect an iPhone, trust the computer, and enable **Developer Mode** on the phone if iOS asks.
8. Select the GolfCoach scheme and your device, then Run.

On a free Apple ID the app expires after 7 days; run it again from Xcode to reinstall.

### Simulator

```bash
xcodebuild -scheme GolfCoach -destination 'platform=iOS Simulator,name=iPhone 16' -configuration Debug build
```

Use any installed iOS 17+ simulator name from `xcrun simctl list devices available`.

### Package tests

```bash
cd Packages/GolfCore
swift test
```

### Regenerating the Xcode project

The committed `.xcodeproj` is the source of truth for opening in Xcode. If you edit `project.yml`:

```bash
brew install xcodegen
xcodegen generate
```

## Project structure

```
Packages/GolfCore/          Models, stats, unofficial handicap, fixtures, unit tests
GolfCoach/                  SwiftUI app, SwiftData persistence, charts
GolfCoachUITests/           Smoke UI tests
GolfCoach.xcodeproj         Xcode app project
project.yml                 XcodeGen spec
```

`GolfCore` uses plain Swift value types (`Course`, `Round`, `HoleScore`). The app maps those to SwiftData entities and stores everything on device only.

A `Shot` value type is already in `GolfCore` so later milestones can attach launch-monitor, video, or Watch shots to a round without rewriting `HoleScore`. Milestone 1 does not record shots.

## Using the app

1. **Courses** — add a 9- or 18-hole course, tee sets (rating and slope), hole pars, and stroke indexes.
2. **Rounds** — start a round, then enter each hole with large score/putts steppers, fairway buttons, and GIR toggles. Confirming GIR advances to the next hole.
3. **Stats** — scoring average, score vs par, fairways, GIR, putting, up-and-down, sand saves, penalties, par 3/4/5 averages, and trend charts.
4. **Handicap** — unofficial index and trend after three completed 18-hole rounds.

Raw per-hole data is stored. Totals, percentages, differentials, and the index are derived.

## Stats definitions

- **Fairways hit %** — hits divided by par 4 and par 5 holes. Par 3s are excluded.
- **GIR %** — holes marked GIR divided by holes played.
- **Putts per GIR** — putts on GIR holes divided by GIR count.
- **3-putt rate** — holes with 3 or more putts divided by holes played.
- **Up-and-down %** — missed GIR and holed out in two strokes or fewer from the regulation attempt (`score <= par`).
- **Sand save %** — holes with at least one sand shot and a score of par or better.
- **Scoring average / putts per round / penalties per round** — 18-hole completed rounds only, so 9-hole scores do not pull the averages down. Percentage stats use every completed hole.

## Unofficial handicap

This is a WHS-style calculator for personal tracking. It is **not** an official Handicap Index.

Implemented:

- Differential = `(113 / Slope) × (Adjusted Gross Score − Course Rating)`, rounded to a tenth (`.5` rounds upward; minus differentials follow WHS Rule 5.1c).
- Before an index exists, each hole is capped at **par + 5**.
- After an index exists, **net double bogey** is applied from Course Handicap and stroke indexes. If a course has no stroke indexes, hole number is used.
- Index uses the WHS table for fewer than 20 scores:

| Scores | Differentials used | Adjustment |
| --- | --- | --- |
| 3 | Lowest 1 | −2.0 |
| 4 | Lowest 1 | −1.0 |
| 5 | Lowest 1 | 0 |
| 6 | Lowest 2 | −1.0 |
| 7–8 | Lowest 2 | 0 |
| 9–11 | Lowest 3 | 0 |
| 12–14 | Lowest 4 | 0 |
| 15–16 | Lowest 5 | 0 |
| 17–18 | Lowest 6 | 0 |
| 19 | Lowest 7 | 0 |
| 20 | Lowest 8 | 0 |

- With 20 or more scores, the index is the average of the best 8 of the most recent 20 differentials.
- Fewer than 3 acceptable scores: no index.
- Maximum displayed index is 54.0.

Simplifications:

- Playing Conditions Calculation is always 0.
- Soft cap, hard cap, and exceptional-score reductions are not applied.
- Only completed 18-hole rounds are acceptable scores. 9-hole expected-score conversion is not applied.
- No committee adjustments and no Low Handicap Index.

## Milestone roadmap

- **M1 (this release)** — round logging, stats dashboard, unofficial handicap.
- **M2** — benchmark “where am I losing strokes”, practice log, and drill library.
- **M3** — launch monitor CSV import into the shared Shot record.
- **M4** — swing video pose metrics and a ball-flight tracer (Apple Vision).
- **M5** — Apple Watch swing detection.
- **M6** — strokes gained, goals, and third-party imports.

## Privacy

All data stays on the device. This public repository contains no API keys, signing certificates, or personal round data.

## License

No license has been chosen yet. All rights reserved by the repository owner unless a license file is added later.
