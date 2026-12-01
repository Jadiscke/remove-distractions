# iCloud Drive sync shell

Blocklists and schedules sync as plain JSON files. There is no custom server.

## Backends

| Build | Entitlements | Root |
| --- | --- | --- |
| Debug / personal team | Empty `*.personal-team.entitlements` | Application Support `RemoveDistractions/Sync/` |
| Release / paid team | CloudDocuments + ubiquity container | Ubiquity `Documents/RemoveDistractions/` |

Runtime picks the root with `FileManager.url(forUbiquityContainerIdentifier:)`. A `nil` URL means local fallback, not a hard failure. That keeps free personal-team installs workable.

Placeholder container id: `iCloud.app.removedistractions`. Replace it with a team-owned id before real multi-device testing.

## Folder layout

```
<syncRoot>/
  blocklists/
    <slug-id>.blocklist.json
  schedules/
    <slug-id>.schedule.json
```

Encode and decode through `DocumentCodec`. Validate with `BlocklistValidation` / `ScheduleValidation` before accept. Conflict policy for this shell is last writer wins per file. `NSFileCoordinator` and download queries are TODO before concurrent multi-device edits.

## Triggers

- **Manual:** **Sync Now** (Mac also ⌘R) always runs.
- **Automatic:** on launch and when the scene becomes active, if the last successful sync is older than 24 hours (rolling window).

Background refresh (`BGAppRefreshTask` / `NSBackgroundActivityScheduler`) is stubbed only. Foreground checks are the reliable ≥1/day path while the app is opened.

## Package

Shared code lives in `Packages/RemoveDistractionsSync` (`DocumentSyncStore`, `SyncController`, `DailySyncPolicy`). Apps import it next to `RemoveDistractionsModels`.

## How to test

1. Local store without Xcode apps:

```bash
cd Packages/RemoveDistractionsSync && swift test
```

2. Mac Debug (personal team): open `apps/RemoveDistractions.xcodeproj`, run **RemoveDistractionsMac**, tap **Sync Now**. Backend label should say local-only. Files appear under Application Support `RemoveDistractions/Sync/`.

3. Paid-team iCloud: set a real container id in the Developer portal and entitlements, use Release entitlements, sign into iCloud, then sync on two devices.

See [local-testing.md](local-testing.md) for signing and Family Controls limits.
