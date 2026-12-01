# Local testing vs Apple Developer Program

This repo scaffolds a **Mac** SwiftUI app, an **iOS** SwiftUI app, shared Swift packages for blocklist/schedule JSON, and an iCloud Drive sync shell. Blocking backends are **not** implemented yet.

## Free path (maximize for v1 personal testing)

Use a **free Apple ID** with an **Xcode personal team** and install only on **your own devices**.

| Step | Mac | iPhone |
| --- | --- | --- |
| Open | `apps/RemoveDistractions.xcodeproj` | same |
| Signing | Personal team, unique bundle id | Personal team, unique bundle id |
| Entitlements | Debug uses `RemoveDistractionsMac.personal-team.entitlements` (no iCloud/NE yet) | Debug uses `RemoveDistractionsiOS.personal-team.entitlements` (no Family Controls / iCloud) |
| Run | My Mac | Physical device (Simulator cannot exercise Screen Time auth usefully) |
| What works | UI, shared JSON models, Sync Now + daily gate against local Application Support | UI, model wiring, Sync Now + daily gate (local fallback), placeholder auth button |

Personal-team installs expire and need periodic re-sign. That is enough for early UI and document-flow testing.

### Shared package without Xcode apps

From the repo root:

```bash
cd Packages/RemoveDistractionsModels && swift test
cd ../RemoveDistractionsSync && swift test
```

Node contract stays authoritative:

```bash
npm test
```

## When the paid Apple Developer Program ($99/yr) is required

You need a paid membership when you leave pure local personal-team limits, including:

- **Family Controls managed entitlement** approval for the iOS app and each Screen Time extension
- **TestFlight** or **App Store** distribution on iPhone
- Reliable **iCloud** container setup under a team you control for multi-device sync testing beyond ad-hoc personal containers
- **Mac Developer ID** signing + **notarization** for shareable direct-download builds (and later Mac App Store if desired)
- Network Extension / system-extension distribution for the Mac content filter

Decision record: keep requesting Family Controls; Mac ships **notarized Developer ID / direct download first**, not MAS day one. Sync is **iCloud Drive** files (auto ≥ once/day + manual button), no custom always-on server. Layout and APIs: [sync.md](sync.md).

## Honest blockers in this scaffold

- iOS `com.apple.developer.family-controls` will not sign for TestFlight/App Store until Apple approves the managed entitlement on a paid team.
- Mac content-filter / helper targets are placeholders only.
- Hard unlock and real blocking are intentionally out of scope for this scaffold.
- This machine's Xcode install may lack the iOS Simulator runtime (`iOS … is not installed` under Components). Install the platform in Xcode to build/run the iOS target; Mac Debug build was verified without that SDK.
- Bundle ids (`app.removedistractions.*`) and the placeholder iCloud container id must be changed to ids you control before real signing/sync.
- Personal-team Debug sync uses a **local Application Support** mirror. Real cross-device iCloud Drive needs a paid team container.
