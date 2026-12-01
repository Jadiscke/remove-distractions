# Schedule document

A schedule names when selected blocklist targets are blocked. The value is JSON. iPhone and Mac can both read it. Version 1 has seven keys: `schemaVersion`, `id`, `name`, `blocklistId`, `targetIds`, `timeZone`, and `windows`.

The shape is `schema/schedule.schema.json` (JSON Schema draft 2020-12). String patterns and length limits in the parser come from that file. An example is `examples/weekday-focus.schedule.json`.

Hard unlock is not a field in this file. It is a separate document that cites this schedule's `id`. Version 1 rejects every other key, including `hardUnlock`.

## Document

| Field | Required | Meaning |
| --- | --- | --- |
| `schemaVersion` | yes | Integer `1`. Any other value is invalid. |
| `id` | yes | Stable id for the schedule. A later hard-unlock document stores it as `scheduleId`. |
| `name` | yes | Name shown for this schedule. |
| `blocklistId` | yes | Id of the cited blocklist document. |
| `targetIds` | yes | Target ids from that blocklist. At least one. Unique in this file. |
| `timeZone` | yes | IANA time zone for every window. |
| `windows` | yes | Recurring weekly windows. At least one. |

## Identifiers

`id`, `blocklistId`, each `targetIds` entry, and each window `id` use the same slug pattern as the blocklist document. The first character is a lowercase letter. The rest are lowercase letters, digits, or hyphens. The maximum length is 64 characters.

`name` is 1 to 80 characters. It has no leading or trailing whitespace.

Window ids are unique in the file. Target ids are unique in the file. The parser does not open the cited blocklist. A platform resolves `blocklistId` and `targetIds` against the stored blocklist.

## Time zone

`timeZone` is an IANA name such as `America/Sao_Paulo` or `UTC`. Every `start` and `end` is a wall-clock time in that zone. The parser accepts a name only when `Intl.DateTimeFormat` accepts it.

## Windows

```json
{
  "id": "morning",
  "daysOfWeek": ["mon", "tue", "wed", "thu", "fri"],
  "start": "09:00",
  "end": "12:00"
}
```

`daysOfWeek` is a non-empty array. Allowed values are `mon`, `tue`, `wed`, `thu`, `fri`, `sat`, and `sun`. Values must be unique in the array. Each value names a weekday when the window starts.

`start` and `end` are local times as `HH:MM` in 24-hour form. The active interval is half-open: `[start, end)`.

When `end` is later than `start`, the window stays on one calendar day.

When `end` is earlier than `start`, the window crosses midnight. `daysOfWeek` still names the start day. A window with `daysOfWeek: ["mon"]`, `start: "22:00"`, and `end: "06:00"` is active from Monday 22:00 through Tuesday 06:00 in `timeZone`.

`start` and `end` must differ. A zero-length window is invalid.

## Active evaluation

`isScheduleActive` in `src/parse-schedule.mjs` answers whether any window covers an instant.

1. Convert the instant to the schedule's `timeZone`.
2. Read the local weekday and local minutes since midnight.
3. A same-day window matches when that weekday is listed and the minutes satisfy `start <= minutes < end`.
4. An overnight window matches when the listed start weekday has `minutes >= start`, or the previous weekday is listed and `minutes < end`.

The schedule is active when any window matches.

## Uniqueness

These rules apply to an otherwise valid document.

| Code | When it is reported |
| --- | --- |
| `duplicate-target-id` | A `targetIds` entry repeats an earlier entry. |
| `duplicate-id` | A window `id` repeats an earlier window `id`. |
| `duplicate-day` | A `daysOfWeek` value repeats inside one window. |

The path is a JSON pointer to the second entry.

## How hard unlock attaches

Do not add unlock methods to this schema. Keep "when" here. Put "how to escape" in the sibling hard-unlock document (`docs/hard-unlock.md`).

```json
{
  "schemaVersion": 1,
  "id": "weekday-focus-unlock",
  "scheduleId": "weekday-focus"
}
```

- `scheduleId` equals this file's `id`.

Because unlock documents point at ids, one schedule can sit under several unlock rules without copying windows. v1 still ships one policy per schedule in the example set.

## Overlapping schedules

v1 forbids two schedules from covering the same instant. `findScheduleOverlaps` in `src/parse-schedule.mjs` (and `ScheduleValidation.findOverlaps` in Swift) reports overlapping pairs over a representative week. Platforms should reject an overlapping set before treating more than one schedule as active.

## Parser

`parseSchedule` in `src/parse-schedule.mjs` accepts a JSON string or a value.

A valid document returns `{ ok: true, value }`. `value` is a copy of the document.

An invalid document returns `{ ok: false, errors }`. Each error has `path` and `code`. `path` is a JSON pointer. An empty path means the whole document.

| Code | When it is reported |
| --- | --- |
| `json` | The string is not JSON. |
| `schema` | A field is missing, unknown, or the wrong shape. This includes an unknown time zone and a window whose `start` equals `end`. |
| `duplicate-target-id` | See Uniqueness. |
| `duplicate-id` | See Uniqueness. |
| `duplicate-day` | See Uniqueness. |

When a field has the wrong shape, `parseSchedule` returns those errors and skips the uniqueness rules. The package exports the parser as `./schedule` and the schema as `./schedule.schema.json`.

## Out of scope for v1

The schema does not cover one-off calendar dates, exceptions, per-window target overrides, an `enabled` flag, or sync timestamps. Hard unlock lives in the sibling document. Add the rest in a later `schemaVersion` if a platform needs them.
