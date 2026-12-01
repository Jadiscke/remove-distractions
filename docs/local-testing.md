# Local testing vs Apple Developer Program

This repo scaffolds a **Mac** SwiftUI app (+ content-filter system extension stub), an **iOS** SwiftUI app (+ Shield Configuration / Shield Action stubs), shared Swift packages for blocklist/schedule/hard-unlock JSON, and an iCloud Drive sync shell. **Real blocking enforcement is not implemented yet** (filters/shields always allow / defer).

## Free path (maximize for v1 personal testing)

Use a **free Apple ID** with an **Xcode personal team** and install only on **your own devices**.

| Step | Mac | iPhone |
| --- | --- | --- |
| Open | `apps/RemoveDistractions.xcodeproj` | same |
| Signing | Personal team, unique bundle id | Personal team, unique bundle id |
| Entitlements | Debug uses `*.personal-team.entitlements` (no iCloud / Network Extension / Family Controls keys) | Debug uses `*.personal-team.entitlements` on the app **and** both shield extensions |
| Run | My Mac | Physical device (Simulator cannot exercise Screen Time auth usefully) |
| What works | UI, shared JSON models, Sync Now + daily gate against local Application Support, content-filter stub compiles/embeds | UI, model wiring, Sync Now + daily gate (local fallback), Family Controls auth placeholder, shield stubs compile/embed |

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

### Regenerate the Xcode project

After adding or renaming scaffold targets/sources:

```bash
python3 scripts/generate-xcodeproj.py
```

## Blocking stubs (what landed, what did not)

### Mac — content filter system extension

| Piece | Path |
| --- | --- |
| System extension target | `ContentFilter` → `apps/RemoveDistractionsMac/ContentFilterExtension/` |
| Data provider stub | `FilterDataProvider.swift` (always `.allow()`) |
| Custom block page | `Resources/BlockPage.html` + `BlockPage.swift` URL helper (remediation later; macOS has no `NEFilterControlProvider`) |
| Host activation wiring | `ContentFilterInstaller.swift` (`OSSystemExtensionRequest` + `NEFilterManager` notes) |

**Notarized Developer ID path (paid team, shareable builds):**

1. Sign the Mac app and embedded `ContentFilter.systemextension` with **Developer ID Application**.
2. Enable Hardened Runtime (already on in the scaffold).
3. Archive → export, then `xcrun notarytool submit … --wait` and `xcrun stapler staple` the app.
4. On first run, call the host “Request system extension activation” control (or your real install flow). Approve in **System Settings** (Network / Privacy & Security).
5. Later: write an `NEFilterManager` configuration that points at the system extension. This scaffold does **not** save filter preferences yet.
6. Disabling the extension in System Settings is an out-of-band escape, not a hard unlock (see product hard-unlock design).

**Entitlements (Release / paid team files):**

- Host: `com.apple.developer.system-extension.install` + `com.apple.developer.networking.networkextension` = `content-filter-provider-systemextension`
- Extension: `content-filter-provider-systemextension` (+ sandbox)

Personal-team Debug omits those keys so local UI builds can sign.

### iOS — Shield Configuration / Action + Family Controls

| Piece | Path |
| --- | --- |
| Shield Configuration | `apps/RemoveDistractionsiOS/ShieldConfigurationExtension/` |
| Shield Action | `apps/RemoveDistractionsiOS/ShieldActionExtension/` |
| Host Family Controls placeholder | Request button in the iOS app (`.individual`) |

Shield Configuration shows brand + “Unlock…”. Shield Action **defers** on Unlock (no override written). Prefer completing the hard-unlock challenge **in-shield** later; bounce to the host app only if the extension cannot run the challenge.

**Entitlements:**

- Release / paid: `com.apple.developer.family-controls` on the app **and each** Screen Time extension.
- Personal-team Debug: empty entitlement plists (managed Family Controls commonly blocks free signing).

ManagedSettings / DeviceActivity schedule application is still **not** wired. Shields will not appear until the host applies restrictions.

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
- Content filter and shields are **stubs** (allow / defer). No schedule-driven enforcement yet.
- Hard unlock UI / App Group override store not implemented in these extensions.
- This machine's Xcode install may lack the iOS Simulator runtime (`iOS … is not installed` under Components). Install the platform in Xcode to build/run the iOS target; Mac Debug build can be verified without that SDK.
- Bundle ids (`app.removedistracted.*`) and the placeholder iCloud container id must be changed to ids you control before real signing/sync.
- Personal-team Debug sync uses a **local Application Support** mirror. Real cross-device iCloud Drive needs a paid team container.
