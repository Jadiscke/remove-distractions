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

**Early.** Shared blocklist/schedule JSON + Node parsers are in place. A Swift package mirrors those models, and Mac/iOS SwiftUI app skeletons exist (no real blocking or hard unlock yet).

Stack decisions (Mac Developer ID first, local iOS sideload for free testing, Family Controls OK to request, iCloud Drive sync): see Project store `docs/stack-choice.md` when working in the Cursor Project, and repo [`docs/local-testing.md`](docs/local-testing.md) for how to run locally.

## Shared documents

Each document is one JSON file that both platforms can store. Schedules cite a blocklist by id. Hard unlock stays in a later sibling document and attaches by schedule id.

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

From the repository root, with Node.js 20.10 or newer:

```
npm test
```

## Platforms

| Platform | Path | Status |
|----------|------|--------|
| Shared models | [`Packages/RemoveDistractionsModels`](Packages/RemoveDistractionsModels) | Codable + validation aligned with schema |
| iPhone | [`apps/RemoveDistractionsiOS`](apps/RemoveDistractionsiOS) | SwiftUI skeleton + Screen Time entitlement notes |
| Mac | [`apps/RemoveDistractionsMac`](apps/RemoveDistractionsMac) | SwiftUI skeleton; content filter / helper later |
| Xcode | [`apps/RemoveDistractions.xcodeproj`](apps/RemoveDistractions.xcodeproj) | Mac + iOS targets |

## Contributing / running

1. Schema / Node parsers: `npm test`
2. Swift models: `cd Packages/RemoveDistractionsModels && swift test`
3. Apps: open `apps/RemoveDistractions.xcodeproj`, personal-team signing for free local installs — details in [`docs/local-testing.md`](docs/local-testing.md)
4. Prefer small, reviewable changes. Keep docs honest about entitlements and paid Developer Program limits.

## License

License not chosen yet.
