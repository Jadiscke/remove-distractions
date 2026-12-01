# Hard unlock document

A hard unlock policy names the friction a person completes before a temporary override lifts blocking for a cited schedule. The value is JSON. iPhone and Mac can both read it. Version 1 has seven keys: `schemaVersion`, `id`, `name`, `scheduleId`, `challenges`, `grace`, and `allowUnlockAllTargets`.

The shape is `schema/hard-unlock.schema.json` (JSON Schema draft 2020-12). String patterns and length limits in the parser come from that file. An example is `examples/weekday-focus.hard-unlock.json`.

Hard unlock attaches to a **schedule**, not to a blocklist and not to a single window. Device-local overrides and unlock history stay out of this file.

## Document

| Field | Required | Meaning |
| --- | --- | --- |
| `schemaVersion` | yes | Integer `1`. Any other value is invalid. |
| `id` | yes | Stable id for this unlock policy. |
| `name` | yes | Name shown for this policy. |
| `scheduleId` | yes | Id of the cited schedule document. |
| `challenges` | yes | Ordered challenge steps. At least one. |
| `grace` | yes | Override length after success. |
| `allowUnlockAllTargets` | yes | Whether the confirm UI may offer unlock-all for the schedule's `targetIds`. |

Version 1 rejects every other key.

## Identifiers

`id` and `scheduleId` use the same slug pattern as blocklist and schedule documents. The first character is a lowercase letter. The rest are lowercase letters, digits, or hyphens. The maximum length is 64 characters.

`name` is 1 to 80 characters. It has no leading or trailing whitespace.

The parser does not open the cited schedule. A platform resolves `scheduleId` against stored schedules.

## Challenges

Challenges run in array order. Cancel during any step aborts with no override and no partial credit.

### Delay

```json
{ "kind": "delay", "seconds": 60 }
```

`seconds` is an integer from 30 to 300. Recommended v1 default is 60.

### Typing

```json
{
  "kind": "typing",
  "phrase": "I am choosing to open {app} instead of staying focused on {objective}."
}
```

`phrase` is 1 to 280 characters with no leading or trailing whitespace. Exact match after normalizing runs of whitespace to a single space. `{app}` and `{objective}` are optional placeholders substituted at unlock time (target display name and focus objective). The stored phrase is the template the person must type after substitution.

### Steps (iOS option)

```json
{ "kind": "steps", "count": 40 }
```

`count` is an integer from 10 to 20000. Supported for iPhone (HealthKit / Apple Watch). Not required for Mac parity. Keep delay then typing as the shared v1 path; steps may appear as an alternate or add-on later.

### Recommended v1 sequence

Ordered **delay then typing**, matching the example file.

## Grace

```json
{ "grace": { "seconds": 900 } }
```

`grace.seconds` is an integer from 60 to 86400. Recommended v1 default is 900 (15 minutes).

Grace is a fixed duration from grant time. It **continues across schedule window gaps** and into a later window while still unexpired. Do not clip expiry to the current window end. A second unlock restarts grace only after another full challenge.

## Unlock scope

Confirm UI always offers a choice when `allowUnlockAllTargets` is true: unlock the single target that triggered the flow, or every `targetId` on the cited schedule at unlock time. When false, only single-target unlock is allowed. Unlock never invents ids outside the schedule's `targetIds`.

## Missing policy

When no hard-unlock document cites an active schedule, platforms use built-in defaults: delay 60s, the reflective typing phrase from the example, grace 900s, and `allowUnlockAllTargets: true`. `defaultHardUnlockPolicy` in the Node parser and `HardUnlockPolicy.builtInDefault(scheduleId:)` in Swift return that document.

## Schedule overlap

v1 forbids two schedules from covering the same instant. `findScheduleOverlaps` (Node and Swift) walks pairs of schedules and reports overlapping active intervals over a representative week. Platforms should reject a set of schedules that returns any overlap before treating more than one as active.

## Device-local runtime (not synced)

Overrides and unlock history stay on device (App Group / shared container). Suggested shapes live in `RemoveDistractionsModels` as `HardUnlockOverride` and `UnlockHistoryEntry`:

| Field | Meaning |
| --- | --- |
| `scheduleId` | Policy / schedule this override belongs to |
| `targetIds` | Ids currently lifted |
| `expiresAt` | Absolute instant when override ends |
| `grantedAt` | When the challenge succeeded |
| `source` | `shield`, `inApp`, `helper`, or `filter` |

Unlock history v1 stores time and `targetIds` (plus `scheduleId` / `source`) for personal reflection. Live override state does not sync through iCloud Drive. Unlock policy files use last-writer-wins like other documents.

## Sync attach chain

```
workday.blocklist.json            id: workday
weekday-focus.schedule.json       blocklistId: workday
weekday-focus.hard-unlock.json    scheduleId: weekday-focus
```

## Parser

`parseHardUnlock` in `src/parse-hard-unlock.mjs` accepts a JSON string or a value.

A valid document returns `{ ok: true, value }`. `value` is a copy of the document.

An invalid document returns `{ ok: false, errors }`. Each error has `path` and `code`. `path` is a JSON pointer. An empty path means the whole document.

| Code | When it is reported |
| --- | --- |
| `json` | The string is not JSON. |
| `schema` | A field is missing, unknown, or the wrong shape. |

The package exports the parser as `./hard-unlock` and the schema as `./hard-unlock.schema.json`.

## Product honesty (not schema)

Hard unlock is product friction on top of real blocking. Completing a challenge must not revoke Family Controls or re-enable a disabled Mac content filter. Settings / System Settings escapes remain possible and are out-of-band (no grace, no “you unlocked” framing). There is no separate emergency zero-friction unlock in v1.

## Out of scope for this document

Network Extension and Screen Time shield implementation, synced live overrides, parental locks, and requiring steps on Mac.
