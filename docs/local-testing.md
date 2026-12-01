# Local testing vs Apple Developer Program

This repo scaffolds a **Mac** SwiftUI app (+ content-filter system extension with real domain blocking), an **iOS** SwiftUI app (+ Shield Configuration / Shield Action stubs), shared Swift packages for blocklist/schedule/hard-unlock JSON, and an iCloud Drive sync shell.

## Free path (maximize for v1 personal testing)

Use a **free Apple ID** with an **Xcode personal team** and install only on **your own devices**.

| Step | Mac | iPhone |
| --- | --- | --- |
| Open | `apps/RemoveDistractions.xcodeproj` | same |
| Signing | Personal team, unique bundle id | Personal team, unique bundle id |
| Entitlements | Debug uses `*.personal-team.entitlements` (no iCloud / Network Extension / App Group / Family Controls keys) | Debug uses `*.personal-team.entitlements` on the app **and** both shield extensions |
| Run | My Mac | Physical device (Simulator cannot exercise Screen Time auth usefully) |
| What works | UI, shared JSON models, Sync Now + daily gate against local Application Support, content-filter target compiles/embeds; App Group publish is skipped without the entitlement | UI, model wiring, Sync Now + daily gate (local fallback), Family Controls auth placeholder, shield stubs compile/embed |

Personal-team installs expire and need periodic re-sign. That is enough for early UI and document-flow testing. **Real domain blocking needs the Release / paid-team entitlements** (Network Extension + App Group).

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

### Regenerate the Xcode project

After adding or renaming scaffold targets/sources:

```bash
python3 scripts/generate-xcodeproj.py
```

## Mac domain blocking (what landed)

### Data flow

1. Host syncs blocklists + schedules (`DocumentSyncStore` / `SyncController`).
2. Host builds a pure `DomainBlockingSnapshot` (active schedules × domain targets) and writes it to App Group `group.app.removedistracted`.
3. `ContentFilter` (`NEFilterDataProvider`) reads the snapshot + any `HardUnlockOverride` JSON from the same App Group.
4. Matching hosts are **dropped** (macOS content filters expose socket flows; `NEFilterBrowserFlow` / `.remediate` / `remediationMap` are unavailable on Mac). The host records remediation key `block` + `BlockPage.html` in `vendorConfiguration`; the HTML stays bundled in the system extension.
5. A live override (`now < expiresAt` and `targetId` in `override.targetIds`) allows the host through. Challenge UI is still out of scope; overrides are honored when present.

| Piece | Path |
| --- | --- |
| Pure models | `Packages/RemoveDistractionsModels/.../DomainBlocking.swift` |
| App Group store | `Packages/RemoveDistractionsModels/.../DomainBlockingStore.swift` |
| Host publish | `apps/RemoveDistractionsMac/Sources/DomainBlockingPublisher.swift` |
| System extension | `ContentFilter` → `apps/RemoveDistractionsMac/ContentFilterExtension/` |
| Data provider | `FilterDataProvider.swift` |
| Block page | `Resources/BlockPage.html` + `BlockPage.swift` |
| Host activation | `ContentFilterInstaller.swift` (`OSSystemExtensionRequest` + real `NEFilterManager`) |

### Notarized Developer ID path (paid team, shareable builds)

1. Sign the Mac app and embedded `ContentFilter.systemextension` with **Developer ID Application**.
2. Enable Hardened Runtime (already on in the scaffold).
3. Archive → export, then `xcrun notarytool submit … --wait` and `xcrun stapler staple` the app.
4. On first run, call **Request system extension activation**. Approve in **System Settings** (Network / Privacy & Security).
5. Call **Configure NEFilterManager**. The host saves preferences with `filterSockets = true`, `grade = .firewall`, and `vendorConfiguration` noting provider `app.removedistracted.mac.contentfilter` plus remediation key `block` / `BlockPage.html`. (macOS has no `filterBrowsers` or `remediationMap` APIs; those remain iOS-only.)
6. Sync (or rely on the daily gate) so the host publishes a domain-blocking snapshot into the App Group.
7. Disabling the extension in System Settings is an out-of-band escape, not a hard unlock (see product hard-unlock design).

### Entitlements

**Release / paid team**

- Host: `system-extension.install` + `networkextension` = `content-filter-provider-systemextension` + App Group `group.app.removedistracted`
- Extension: `content-filter-provider-systemextension` + sandbox + App Group `group.app.removedistracted`

**Personal-team Debug**

- Omits Network Extension, iCloud, and App Group keys so local UI builds can sign.
- Domain-blocking publish reports App Group unavailable; the filter cannot read a shared snapshot until Release entitlements are used.

### Unsigned compile check

```bash
xcodebuild -project apps/RemoveDistractions.xcodeproj -scheme RemoveDistractionsMac \
  -configuration Debug CODE_SIGNING_ALLOWED=NO build
```

## iOS — Shield Configuration / Action + Family Controls

| Piece | Path |
| --- | --- |
| Shield Configuration | `apps/RemoveDistractionsiOS/ShieldConfigurationExtension/` |
| Shield Action | `apps/RemoveDistractionsiOS/ShieldActionExtension/` |
| Host Family Controls placeholder | Request button in the iOS app (`.individual`) |

Shield Configuration shows brand + “Unlock…”. Shield Action **defers** on Unlock (no override written). Prefer completing the hard-unlock challenge **in-shield** later; bounce to the host app only if the extension cannot run the challenge.

**Entitlements:**

- Release / paid: `com.apple.developer.family-controls` on the app **and each** Screen Time extension.
- Personal-team Debug: empty entitlement plists (managed Family Controls commonly blocks free signing).

ManagedSettings / DeviceActivity schedule application is still **not** wired. Shields will not appear until the host applies restrictions. No iOS shield changes in the Mac domain-blocking work.

## When the paid Apple Developer Program ($99/yr) is required

You need a paid membership when you leave pure local personal-team limits, including:

- **Family Controls managed entitlement** approval for the iOS app and each Screen Time extension
- **TestFlight** or **App Store** distribution on iPhone
- Reliable **iCloud** container setup under a team you control for multi-device sync testing beyond ad-hoc personal containers
- **Mac Developer ID** signing + **notarization** for shareable direct-download builds (and later Mac App Store if desired)
- Network Extension / system-extension distribution for the Mac content filter
- **App Groups** (`group.app.removedistracted`) so the Mac host and content filter share the domain-blocking snapshot and hard-unlock overrides

Decision record: keep requesting Family Controls; Mac ships **notarized Developer ID / direct download first**, not MAS day one. Sync is **iCloud Drive** files (auto ≥ once/day + manual button), no custom always-on server. Layout and APIs: [sync.md](sync.md).

## Honest blockers

- iOS `com.apple.developer.family-controls` will not sign for TestFlight/App Store until Apple approves the managed entitlement on a paid team.
- Personal-team Debug cannot exercise real Network Extension install or App Group domain-blocking publish.
- Hard unlock **challenge UI** is not implemented; overrides are honored when written into the App Group by another path.
- Page `urlPrefix` targets and Mac app-helper blocking remain out of scope.
- This machine's Xcode install may lack the iOS Simulator runtime (`iOS … is not installed` under Components). Install the platform in Xcode to build/run the iOS target; Mac Debug build can be verified without that SDK.
- Bundle ids (`app.removedistracted.*`), App Group id, and the placeholder iCloud container id must be changed to ids you control before real signing/sync.
- Personal-team Debug sync uses a **local Application Support** mirror. Real cross-device iCloud Drive needs a paid team container.
