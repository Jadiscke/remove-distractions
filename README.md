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

**Early.** The repository holds shared blocklist and schedule documents plus parsers that check them. There is no iPhone app, Mac app, runtime scheduler, or unlock flow yet.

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

| Platform | Status |
|----------|--------|
| iPhone   | Planned |
| Mac      | Planned |

## Contributing / running

1. Open an issue to discuss design, platform APIs (Screen Time / FamilyControls, Managed Settings, network filtering, etc.), or UX for hard unlock.
2. Prefer small, reviewable changes once code lands.
3. Keep the README honest — do not add fake install or API docs ahead of implementation.
4. Run `npm test` before sending a change that touches a schema or parser.

## License

License not chosen yet.
