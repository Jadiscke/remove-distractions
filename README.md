# Remove Distractions

Focus tooling for **iPhone** and **Mac** that blocks user-chosen apps and webpages during scheduled time windows, with a hard unlock path that makes cheating deliberately inconvenient.

## Why

When a focus block is active, the easy escape hatch (just reopen the app or site) is usually what breaks the habit. This project aims to raise that friction so staying on task is the path of least resistance.

## Planned features

- **Scheduled blocking** — define time windows when selected apps and sites are unavailable
- **Configurable blocklists** — choose which apps and webpages to restrict
- **Hard unlock** — a high-friction unlock flow so early exits are possible but costly enough to discourage casual cheating
- **Cross-platform** — same intent on iPhone and Mac (implementation details still TBD)

## Status

**Early.** Shared blocklist/schedule/hard-unlock JSON + Node parsers are in place. Swift packages cover models and an iCloud Drive sync shell. Mac/iOS SwiftUI apps wire daily + manual sync. **Mac domain blocking is wired**: the host publishes active domain rules to App Group `group.app.removedistracted`; the content filter remediates/drops matching hosts and honors local hard-unlock overrides when present. iOS shields remain stubs. Hard-unlock challenge UI and Mac app helper are still later.

Stack decisions (Mac Developer ID first, local iOS sideload for free testing, Family Controls OK to request, iCloud Drive sync): see Project store `docs/stack-choice.md` when working in the Cursor Project, [`docs/local-testing.md`](docs/local-testing.md) for local runs (activation, notarization, App Group, signing blockers), and [`docs/sync.md`](docs/sync.md) for sync layout.

## Shared documents

Each document is one JSON file that both platforms can store. Schedules cite a blocklist by id. Hard unlock cites a schedule by id.

### Blocklist

| Piece | Path |
| --- | --- |
| Schema | [`schema/blocklist.schema.json`](schema/blocklist.schema.json) |
| Example | [`examples/workday.blocklist.json`](examples/workday.blocklist.json) |
| Reference | [`docs/blocklist.md`](docs/blocklist.md) |
| Parser | [`src/parse-blocklist.mjs`](src/parse-blocklist.mjs) |

Targets are a closed union: `kind: "app"` with `bundleIds.ios` / `bundleIds.macos`, or `kind: "web"` with `scope: "domain"` (`domains[]`) or `scope: "page"` (`urlPrefix`).

### Schedule

| Piece | Path |
| --- | --- |
| Schema | [`schema/schedule.schema.json`](schema/schedule.schema.json) |
| Example | [`examples/weekday-focus.schedule.json`](examples/weekday-focus.schedule.json) |
| Reference | [`docs/schedule.md`](docs/schedule.md) |
| Parser | [`src/parse-schedule.mjs`](src/parse-schedule.mjs) |

A schedule cites `blocklistId` and `targetIds`, sets one IANA `timeZone`, and lists recurring `windows` with `daysOfWeek`, `start`, and `end`.

### Hard unlock

| Piece | Path |
| --- | --- |
| Schema | [`schema/hard-unlock.schema.json`](schema/hard-unlock.schema.json) |
| Example | [`examples/weekday-focus.hard-unlock.json`](examples/weekday-focus.hard-unlock.json) |
| Reference | [`docs/hard-unlock.md`](docs/hard-unlock.md) |
| Parser | [`src/parse-hard-unlock.mjs`](src/parse-hard-unlock.mjs) |

A policy cites `scheduleId`, lists ordered `challenges` (v1: delay then typing; steps allowed for iOS), and sets `grace.seconds`. Missing policies fall back to built-in defaults. Overlapping schedules are rejected by `findScheduleOverlaps`.

From the repository root, with Node.js 20.10 or newer:

```
npm test
```

## Platforms

| Platform | Path | Status |
|----------|------|--------|
| Shared models | [`Packages/RemoveDistractionsModels`](Packages/RemoveDistractionsModels) | Codable + validation + domain-blocking snapshot/decision + App Group store |
| Sync shell | [`Packages/RemoveDistractionsSync`](Packages/RemoveDistractionsSync) | iCloud Drive / local fallback JSON store |
| iPhone | [`apps/RemoveDistractionsiOS`](apps/RemoveDistractionsiOS) | SwiftUI + Shield Configuration/Action stubs; Family Controls placeholder |
| Mac | [`apps/RemoveDistractionsMac`](apps/RemoveDistractionsMac) | SwiftUI + content-filter domain blocking (App Group snapshot, NEFilterManager, BlockPage); app helper later |
| Xcode | [`apps/RemoveDistractions.xcodeproj`](apps/RemoveDistractions.xcodeproj) | Mac + iOS hosts + ContentFilter / shield targets |

## Contributing / running

1. Schema / Node parsers: `npm test`
2. Swift models: `cd Packages/RemoveDistractionsModels && swift test`
3. Sync shell: `cd Packages/RemoveDistractionsSync && swift test`
4. Apps: open `apps/RemoveDistractions.xcodeproj`, personal-team signing for free local installs — details in [`docs/local-testing.md`](docs/local-testing.md)
5. Prefer small, reviewable changes. Keep docs honest about entitlements and paid Developer Program limits.

## License

License not chosen yet.
