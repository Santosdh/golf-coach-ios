# Golf Coach

Golf Coach is a native iPhone app for logging rounds, reviewing scoring stats, tracking an **unofficial** handicap, and turning recent gaps into practice. Data stays on device: SwiftUI, SwiftData, and Swift Charts, with no iCloud or CloudKit.

The scoring, handicap, gap, and drill-recommendation math lives in the `GolfCore` Swift package so it can be unit-tested without the app target.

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
Packages/GolfCore/          Models, stats, handicap, typical benchmarks, drills, unit tests
GolfCoach/                  SwiftUI app, SwiftData persistence, charts
GolfCoachUITests/           Smoke UI tests
GolfCoach.xcodeproj         Xcode app project
project.yml                 XcodeGen spec
```

`GolfCore` uses plain Swift value types (`Course`, `Round`, `HoleScore`, `Drill`). The app maps those to SwiftData entities and stores everything on device only.

A `Shot` value type is already in `GolfCore` so later milestones can attach launch-monitor, video, or Watch shots to a round without rewriting `HoleScore`.

## Using the app

1. **Courses** — add a 9- or 18-hole course, tee sets (rating and slope), hole pars, and stroke indexes. Courses live under **More**.
2. **Rounds** — start a round, then enter each hole with large score/putts steppers, fairway buttons, and GIR toggles. Confirming GIR advances to the next hole.
3. **Stats** — scoring average, score vs par, fairways, GIR, putting, up-and-down, sand saves, penalties, par 3/4/5 averages, and trend charts. Open **Where am I losing strokes** to compare recent rounds with typical numbers for your target band.
4. **Practice** — log date, duration, location, focus, optional drill, reps/score, and notes. The chart shows practice time by focus.
5. **Drills** — coach starter library, including fault drills kept for later video work.
6. **Handicap** — unofficial index and trend after three completed 18-hole rounds.
7. **Settings** — target typical band (default 15, the 15–20 range), gap window (default last 10), and editable typical benchmarks.

Raw per-hole data is stored. Totals, percentages, differentials, and the index are derived.

## Stats definitions

- **Fairways hit %** — hits divided by par 4 and par 5 holes. Par 3s are excluded.
- **GIR %** — holes marked GIR divided by holes played.
- **Putts per GIR** — putts on GIR holes divided by GIR count.
- **3-putt rate** — percent of holes with 3 or more putts.
- **Up-and-down %** — percent of missed-GIR holes saved at par or better.
- **Sand save %** — holes with at least one sand shot and a score of par or better.
- **Scoring average / putts per round / penalties per round** — 18-hole completed rounds only, so 9-hole scores do not pull the averages down. Percentage stats use every completed hole.

## Typical benchmarks

The app labels these values **typical**. They are coaching estimates of amateur averages, not tied to one dataset. The shipped table is in `Packages/GolfCore/Sources/GolfCore/Resources/benchmarks.json` and can be replaced without code changes. Golfers can also edit the values in Settings.

Default target band is 15, covering the 15–20 starting range.

### Gap ranking heuristic

1. Compare the selected window (default last 10 completed rounds) with the target band's typical values.
2. Keep stats where the golfer is worse than that typical value.
3. Rank those gaps by distance from the next lower (better) handicap band, divided by the spread between the target band and that better band.
4. Show the top 2 gaps with a plain-language explanation and 2 recommended drills.

Scratch has no better band, so its spread is measured against the 5 band.

## Drill recommendations

- Recommend 2 drills per gap, lowest difficulty first. If a stat has fewer than 2 mapped drills, fill from related stats such as other putting drills.
- Promote to the next difficulty once the golfer hits a drill's success metric in 3 sessions at the current difficulty for that stat.
- A session hits the metric when logged makes/attempts meet the drill's `success` text, such as `7/10`.
- Fault drills (`target` starts with `fault:`) appear in the library and stay available for Milestone 4 video fault detection. They are not stat-mapped yet.

## Seed data schema

Replace these files to update shipped coaching data:

`Packages/GolfCore/Sources/GolfCore/Resources/benchmarks.json`

```json
{
  "schemaVersion": 1,
  "label": "typical",
  "notes": "…",
  "defaultBand": 15,
  "benchmarks": [
    {
      "band": 15,
      "scoringAvg": 87,
      "fairwaysPct": 46,
      "girPct": 28,
      "puttsPerRound": 32.5,
      "threePuttRate": 9,
      "upAndDownPct": 27,
      "sandSavePct": 22,
      "penaltiesPerRound": 1.4
    }
  ]
}
```

Bands are `0, 5, 10, 15, 20, 25, 30`. Percent fields are 0–100. Scoring, putts, and penalties are per 18-hole round.

`Packages/GolfCore/Sources/GolfCore/Resources/drills.json`

```json
{
  "schemaVersion": 1,
  "notes": "…",
  "drills": [
    {
      "name": "Gate Start-Line Drill",
      "category": "driver",
      "target": "fairwaysPct",
      "setup": ["…"],
      "success": "7/10 balls start through the gate",
      "difficulty": 2,
      "reps": "10 balls x 2 sets",
      "why": "",
      "keyFeels": [],
      "commonMistakes": [],
      "easier": "",
      "harder": "",
      "demoSearch": "",
      "confirmation": ["Ball passes cleanly through the gate without touching the sticks"],
      "animation": {
        "scene": "startLine",
        "caption": "Coach prose describing the correct and incorrect versions.",
        "params": { "variant": "gate", "view": "downTheLine" }
      }
    }
  ]
}
```

- `category`: `driver`, `irons`, `wedges`, `chipping`, `putting`, or `swing change`
- `target`: a stat key (`scoringAvg`, `fairwaysPct`, `girPct`, `puttsPerRound`, `puttsPerGIR`, `threePuttRate`, `upAndDownPct`, `sandSavePct`, `penaltiesPerRound`) or `fault:<name>`
- `difficulty`: 1–3
- Optional `id`: if omitted, the app slugifies `name`
- Optional coaching fields, hidden in the UI when empty:
  - `why`: string, shown as **Why it works**
  - `keyFeels`: `[string]`, shown as **What it should feel like**
  - `commonMistakes`: `[string]`, shown as **Common mistakes**
  - `easier`: string, shown as **Make it easier**
  - `harder`: string, shown as **Make it harder**
  - `demoSearch`: YouTube search phrase. The detail screen shows **Watch a demo**, which opens `https://www.youtube.com/results?search_query=<encoded>`
  - `confirmation`: `[string]` of 3–4 observable success signs, shown as **How to know you're doing it right**
  - `animation`: structured scene spec with `scene` (`lowPoint`, `startLine`, `puttLag`, `landingSpot`, `bunkerEntry`, `tempo`, `swingPath`, `alignment`), optional `params` such as `variant` and `view`, and `caption` (the coach's prose, shown under the diagram). Each of the 20 seed drills has its own scene variant so the Canvas animation matches that drill's correct and common-mistake versions.
- **Start this drill** logs makes/attempts from the detail screen, creates a practice session, and updates success rate and difficulty promotion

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

- **M1** — round logging, stats dashboard, unofficial handicap.
- **M2 (this release)** — typical benchmarks, “where am I losing strokes”, practice log, and drill library.
- **M3** — launch monitor CSV import into the shared Shot record.
- **M4** — swing video pose metrics and a ball-flight tracer (Apple Vision). Fault drills in the library are ready to pair with detected faults. 3D golfer model (rigged, motion-captured swings, rotatable camera, slow-mo) for drill visuals and swing comparison.
- **M5** — Apple Watch swing detection.
- **M6** — strokes gained, goals, and third-party imports.

## Privacy

All data stays on the device. This public repository contains no API keys, signing certificates, or personal round data.

## License

No license has been chosen yet. All rights reserved by the repository owner unless a license file is added later.
