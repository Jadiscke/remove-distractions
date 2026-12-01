import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";
import schema from "../schema/hard-unlock.schema.json" with { type: "json" };
import {
  defaultHardUnlockPolicy,
  normalizeUnlockPhrase,
  overrideExpiresAt,
  parseHardUnlock,
  renderUnlockPhrase,
} from "./parse-hard-unlock.mjs";
import { findScheduleOverlaps } from "./parse-schedule.mjs";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const examplePath = join(root, "examples", "weekday-focus.hard-unlock.json");

function exampleText() {
  return readFileSync(examplePath, "utf8");
}

function example() {
  return JSON.parse(exampleText());
}

function assertRejected(value, expected) {
  const result = parseHardUnlock(value);
  assert.equal(result.ok, false, JSON.stringify(result));
  if (result.ok) return;
  const hit = result.errors.some((error) => error.code === expected.code && error.path === expected.path);
  assert.equal(hit, true, JSON.stringify(result.errors));
}

function sameMembers(actual, expected) {
  assert.deepEqual([...actual].sort(), [...expected].sort());
}

test("schema is a closed version 1 document", () => {
  assert.equal(schema.additionalProperties, false);
  assert.equal(schema.properties.schemaVersion.const, 1);
  sameMembers(schema.required, [
    "schemaVersion",
    "id",
    "name",
    "scheduleId",
    "challenges",
    "grace",
    "allowUnlockAllTargets",
  ]);
  sameMembers(Object.keys(schema.properties), [
    "schemaVersion",
    "id",
    "name",
    "scheduleId",
    "challenges",
    "grace",
    "allowUnlockAllTargets",
  ]);
  assert.equal(schema.properties.challenges.minItems, 1);
  assert.equal(schema.$defs.delayChallenge.properties.seconds.minimum, 30);
  assert.equal(schema.$defs.delayChallenge.properties.seconds.maximum, 300);
  assert.equal(schema.$defs.grace.properties.seconds.minimum, 60);
  assert.equal(schema.$defs.grace.properties.seconds.maximum, 86400);
  assert.equal(schema.$defs.stepsChallenge.properties.count.minimum, 10);
});

test("the example file is a valid hard unlock policy", () => {
  const result = parseHardUnlock(exampleText());
  assert.equal(result.ok, true, JSON.stringify(result));
  if (!result.ok) return;
  assert.equal(result.value.schemaVersion, 1);
  assert.equal(result.value.id, "weekday-focus-unlock");
  assert.equal(result.value.scheduleId, "weekday-focus");
  assert.equal(result.value.grace.seconds, 900);
  assert.equal(result.value.allowUnlockAllTargets, true);
  assert.deepEqual(
    result.value.challenges.map((challenge) => challenge.kind),
    ["delay", "typing"],
  );
});

test("an object input parses to a copy", () => {
  const input = example();
  const result = parseHardUnlock(input);
  assert.equal(result.ok, true, JSON.stringify(result));
  if (!result.ok) return;
  result.value.name = "Changed";
  result.value.challenges.pop();
  assert.equal(input.name, "Weekday Focus unlock");
  assert.equal(input.challenges.length, 2);
});

test("rejects text that is not JSON", () => {
  assert.deepEqual(parseHardUnlock("{"), {
    ok: false,
    errors: [{ path: "", code: "json" }],
  });
});

test("rejects a document that is not an object", () => {
  assertRejected([], { code: "schema", path: "" });
  assertRejected(null, { code: "schema", path: "" });
});

test("rejects a schema version other than 1", () => {
  const doc = example();
  doc.schemaVersion = 2;
  assertRejected(doc, { code: "schema", path: "/schemaVersion" });
});

test("rejects an unknown root field", () => {
  const doc = example();
  doc.emergencyUnlock = true;
  assertRejected(doc, { code: "schema", path: "/emergencyUnlock" });
});

test("rejects a missing required field", () => {
  const missing = example();
  delete missing.scheduleId;
  assertRejected(missing, { code: "schema", path: "/scheduleId" });
});

test("rejects an empty challenges list", () => {
  const doc = example();
  doc.challenges = [];
  assertRejected(doc, { code: "schema", path: "/challenges" });
});

test("rejects an unknown challenge kind", () => {
  const doc = example();
  doc.challenges = [{ kind: "captcha" }];
  assertRejected(doc, { code: "schema", path: "/challenges/0/kind" });
});

test("rejects delay seconds out of range", () => {
  const low = example();
  low.challenges[0].seconds = 10;
  assertRejected(low, { code: "schema", path: "/challenges/0/seconds" });

  const high = example();
  high.challenges[0].seconds = 301;
  assertRejected(high, { code: "schema", path: "/challenges/0/seconds" });
});

test("rejects grace seconds out of range", () => {
  const doc = example();
  doc.grace.seconds = 30;
  assertRejected(doc, { code: "schema", path: "/grace/seconds" });
});

test("accepts a steps challenge for the iOS option", () => {
  const result = parseHardUnlock({
    schemaVersion: 1,
    id: "walk-unlock",
    name: "Walk unlock",
    scheduleId: "weekday-focus",
    challenges: [{ kind: "steps", count: 40 }],
    grace: { seconds: 900 },
    allowUnlockAllTargets: true,
  });
  assert.equal(result.ok, true, JSON.stringify(result));
});

test("defaultHardUnlockPolicy matches the recommended v1 sequence", () => {
  const policy = defaultHardUnlockPolicy("weekday-focus");
  const result = parseHardUnlock(policy);
  assert.equal(result.ok, true, JSON.stringify(result));
  if (!result.ok) return;
  assert.equal(result.value.scheduleId, "weekday-focus");
  assert.equal(result.value.id, "weekday-focus-unlock");
  assert.deepEqual(
    result.value.challenges.map((challenge) => challenge.kind),
    ["delay", "typing"],
  );
  assert.equal(result.value.challenges[0].seconds, 60);
  assert.equal(result.value.grace.seconds, 900);
  assert.equal(result.value.allowUnlockAllTargets, true);
});

test("overrideExpiresAt does not clip to a window end", () => {
  const grantedAt = new Date("2026-03-02T17:50:00.000Z");
  const expires = overrideExpiresAt(grantedAt, 900);
  assert.equal(expires.toISOString(), "2026-03-02T18:05:00.000Z");
});

test("normalizeUnlockPhrase collapses whitespace", () => {
  assert.equal(normalizeUnlockPhrase("  I am   choosing  "), "I am choosing");
});

test("renderUnlockPhrase substitutes placeholders", () => {
  assert.equal(
    renderUnlockPhrase("I open {app} instead of {objective}.", {
      app: "Instagram",
      objective: "Weekday Focus",
    }),
    "I open Instagram instead of Weekday Focus.",
  );
});

test("findScheduleOverlaps reports two schedules that share an active slot", () => {
  const morning = {
    schemaVersion: 1,
    id: "morning-focus",
    name: "Morning",
    blocklistId: "workday",
    targetIds: ["instagram"],
    timeZone: "UTC",
    windows: [{ id: "am", daysOfWeek: ["mon"], start: "09:00", end: "12:00" }],
  };
  const overlap = {
    schemaVersion: 1,
    id: "deep-work",
    name: "Deep work",
    blocklistId: "workday",
    targetIds: ["slack"],
    timeZone: "UTC",
    windows: [{ id: "mid", daysOfWeek: ["mon"], start: "11:00", end: "13:00" }],
  };
  const hits = findScheduleOverlaps([morning, overlap]);
  assert.equal(hits.length, 1);
  assert.equal(hits[0].leftId, "deep-work");
  assert.equal(hits[0].rightId, "morning-focus");
});

test("findScheduleOverlaps accepts adjacent non-overlapping windows", () => {
  const morning = {
    schemaVersion: 1,
    id: "morning-focus",
    name: "Morning",
    blocklistId: "workday",
    targetIds: ["instagram"],
    timeZone: "UTC",
    windows: [{ id: "am", daysOfWeek: ["mon"], start: "09:00", end: "12:00" }],
  };
  const afternoon = {
    schemaVersion: 1,
    id: "afternoon-focus",
    name: "Afternoon",
    blocklistId: "workday",
    targetIds: ["slack"],
    timeZone: "UTC",
    windows: [{ id: "pm", daysOfWeek: ["mon"], start: "12:00", end: "15:00" }],
  };
  assert.deepEqual(findScheduleOverlaps([morning, afternoon]), []);
});
