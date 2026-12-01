# Blocklist document

A blocklist names the apps and web targets a person wants blocked. The value is JSON. iPhone and Mac can both read it. Version 1 has four keys: `schemaVersion`, `id`, `name`, and `targets`.

The shape is `schema/blocklist.schema.json` (JSON Schema draft 2020-12). String patterns and length limits in the parser come from that file. An example is `examples/workday.blocklist.json`.

Schedules and hard unlock are not fields in this file. They are separate documents that cite this list's `id` and the chosen target `id` values. Keep a target `id` stable when `displayName` changes. Version 1 rejects every other key, including `schedules` and `hardUnlock`.

## Document

| Field | Required | Meaning |
| --- | --- | --- |
| `schemaVersion` | yes | Integer `1`. Any other value is invalid. |
| `id` | yes | Stable id for the list. A later schedule stores it as `blocklistId`. |
| `name` | yes | Name shown for this list. |
| `targets` | yes | Apps and web targets, in display order. `[]` is valid. |

## Identifiers

`id` on the document and `id` on a target use one pattern. The first character is a lowercase letter. The rest are lowercase letters, digits, or hyphens. The maximum length is 64 characters.

`name` and `displayName` are 1 to 80 characters. They have no leading or trailing whitespace.

Target ids are unique in the file.

## App targets

```json
{
  "kind": "app",
  "id": "slack",
  "displayName": "Slack",
  "bundleIds": {
    "ios": "com.tinyspeck.chatlyio",
    "macos": "com.tinyspeck.slackmacgap"
  }
}
```

`kind` is `app`. `bundleIds` contains `ios`, `macos`, or both. At least one is required. Each value is an Apple bundle id (`CFBundleIdentifier`).

One target is one app the person named. The two keys exist because that app often has a different bundle id on iPhone and on Mac. An iPhone-only app sets `ios` and omits `macos`.

The same bundle id may appear once under `ios` and once under `macos`. It may not appear twice under the same platform across the file.

Screen Time tokens and FamilyControls tokens stay on the device. This file stores bundle ids. A platform maps a bundle id to a local token in its own storage.

## Web targets

A web target has `kind` set to `web` and a `scope` of `domain` or `page`.

### Domain

```json
{
  "kind": "web",
  "id": "youtube",
  "displayName": "YouTube",
  "scope": "domain",
  "domains": ["youtube.com", "youtu.be", "youtube-nocookie.com"]
}
```

`domains` is a non-empty array of lowercase ASCII hostnames. Each hostname has at least two labels. A visit matches when `url.host` equals one listed host, or ends with `"." + host`. Store `reddit.com` when the whole site should be blocked. List alias hosts on the same target so one id covers them.

A domain is a hostname. `reddit.com` is valid. `*.reddit.com` is invalid.

### Page

```json
{
  "kind": "web",
  "id": "youtube-shorts",
  "displayName": "YouTube Shorts",
  "scope": "page",
  "urlPrefix": "https://www.youtube.com/shorts"
}
```

`urlPrefix` is an absolute `http` or `https` URL. The host is lowercase ASCII. The URL has no fragment and no user info. Write a non-ASCII host in punycode.

Matching (for a later blocker, not stored here):

1. Drop the visit's fragment.
2. The visit matches if its full URL equals `urlPrefix`.
3. Otherwise parse both URLs. The visit matches only when scheme and host match, and the path equals the prefix path or starts with the prefix path plus `/`. So `/shorts` matches `/shorts` and `/shorts/abc`, and does not match `/shortcake`.

A domain target has `domains` and no `urlPrefix`. A page target has `urlPrefix` and no `domains`.

## Uniqueness

These rules apply to an otherwise valid document.

| Code | When it is reported |
| --- | --- |
| `duplicate-id` | A target `id` repeats an earlier target `id`. |
| `duplicate-bundle-id` | An `ios` or `macos` bundle id repeats on that same platform. |
| `duplicate-domain` | A hostname in `domains` repeats anywhere in the file. |
| `duplicate-url-prefix` | A `urlPrefix` value repeats. |

The path is a JSON pointer to the second entry. A domain target and a page target on that site may both appear. How those two targets combine is left to a later version.

## How schedules and hard unlock attach

Do not add windows, weekdays, or unlock methods to this schema. Keep "what is blocked" here. Put "when" in a schedule document and "how to escape" in a hard-unlock document.

The schedule document is defined in [`docs/schedule.md`](schedule.md). It cites this list with `blocklistId` and selected `targets[].id` values as `targetIds`.

- `blocklistId` equals this file's `id`.
- `targetIds` lists some of this file's `targets[].id` values. Always send `blocklistId` with `targetIds`. Target ids are unique per file, not globally.

A hard-unlock rule belongs with the active schedule, not in this file. See [`docs/schedule.md`](schedule.md) for the attach sketch.

Because later documents point at ids, one blocklist can sit under several schedules without copying targets.

## Parser

`parseBlocklist` in `src/parse-blocklist.mjs` accepts a JSON string or a value.

A valid document returns `{ ok: true, value }`. `value` is a copy of the document.

An invalid document returns `{ ok: false, errors }`. Each error has `path` and `code`. `path` is a JSON pointer. An empty path means the whole document.

| Code | When it is reported |
| --- | --- |
| `json` | The string is not JSON. |
| `schema` | A field is missing, unknown, or the wrong shape. |
| `duplicate-id` | See Uniqueness. |
| `duplicate-bundle-id` | See Uniqueness. |
| `duplicate-domain` | See Uniqueness. |
| `duplicate-url-prefix` | See Uniqueness. |

When a field has the wrong shape, `parseBlocklist` returns those errors and skips the uniqueness rules. The package exports the parser as `.` and the schema as `./schema.json`.

## Out of scope for v1

The schema does not cover categories, icon URLs, allowlists, app groups, an `enabled` flag, sync timestamps, or device tokens. Add those in a later `schemaVersion` or a sibling document if a platform needs them.
