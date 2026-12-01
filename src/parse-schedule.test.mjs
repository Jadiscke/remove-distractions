import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";
import schema from "../schema/schedule.schema.json" with { type: "json" };
import { isScheduleActive, parseSchedule, windowContains } from "./parse-schedule.mjs";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const examplePath = join(root, "examples", "weekday-focus.schedule.json");

function exampleText() {
  return readFileSync(examplePath, "utf8");
}

function example() {
  return JSON.parse(exampleText());
}

function assertRejected(value, expected) {
  const result = parseSchedule(value);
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
    "blocklistId",
    "targetIds",
    "timeZone",
    "windows",
  ]);
  sameMembers(Object.keys(schema.properties), [
    "schemaVersion",
    "id",
    "name",
    "blocklistId",
    "targetIds",
    "timeZone",
    "windows",
  ]);
  assert.equal(schema.properties.targetIds.minItems, 1);
  assert.equal(schema.properties.windows.minItems, 1);
  assert.equal(schema.$defs.window.additionalProperties, false);
  sameMembers(schema.$defs.window.required, ["id", "daysOfWeek", "start", "end"]);
  sameMembers(schema.$defs.dayOfWeek.enum, ["mon", "tue", "wed", "thu", "fri", "sat", "sun"]);
});

test("the example file is a valid schedule", () => {
  const result = parseSchedule(exampleText());
  assert.equal(result.ok, true, JSON.stringify(result));
  if (!result.ok) return;
  assert.equal(result.value.schemaVersion, 1);
  assert.equal(result.value.id, "weekday-focus");
  assert.equal(result.value.blocklistId, "workday");
  assert.equal(result.value.timeZone, "America/Sao_Paulo");
  assert.deepEqual(result.value.targetIds, ["instagram", "slack", "reddit"]);
  assert.deepEqual(
    result.value.windows.map((window) => window.id),
    ["morning", "afternoon"],
  );
});

test("an object input parses to a copy", () => {
  const input = example();
  const result = parseSchedule(input);
  assert.equal(result.ok, true, JSON.stringify(result));
  if (!result.ok) return;
  result.value.name = "Changed";
  result.value.windows.pop();
  assert.equal(input.name, "Weekday Focus");
  assert.equal(input.windows.length, 2);
});

test("rejects text that is not JSON", () => {
  assert.deepEqual(parseSchedule("{"), {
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

test("rejects a hard unlock field", () => {
  const doc = example();
  doc.hardUnlock = { holdSeconds: 30 };
  assertRejected(doc, { code: "schema", path: "/hardUnlock" });
});

test("rejects a missing required field", () => {
  const missingZone = example();
  delete missingZone.timeZone;
  assertRejected(missingZone, { code: "schema", path: "/timeZone" });

  const missingWindows = example();
  delete missingWindows.windows;
  assertRejected(missingWindows, { code: "schema", path: "/windows" });
});

test("rejects an empty target id list", () => {
  const doc = example();
  doc.targetIds = [];
  assertRejected(doc, { code: "schema", path: "/targetIds" });
});

test("rejects an empty windows list", () => {
  const doc = example();
  doc.windows = [];
  assertRejected(doc, { code: "schema", path: "/windows" });
});

test("rejects an unknown time zone", () => {
  const doc = example();
  doc.timeZone = "Not/AZone";
  assertRejected(doc, { code: "schema", path: "/timeZone" });
});

test("rejects an unknown weekday", () => {
  const doc = example();
  doc.windows[0].daysOfWeek = ["monday"];
  assertRejected(doc, { code: "schema", path: "/windows/0/daysOfWeek/0" });
});

test("rejects a clock time outside HH:MM", () => {
  const doc = example();
  doc.windows[0].start = "9:00";
  assertRejected(doc, { code: "schema", path: "/windows/0/start" });
});

test("rejects a zero-length window", () => {
  const doc = example();
  doc.windows[0].end = "09:00";
  assertRejected(doc, { code: "schema", path: "/windows/0/end" });
});

test("accepts an overnight window", () => {
  const result = parseSchedule({
    schemaVersion: 1,
    id: "night",
    name: "Night",
    blocklistId: "workday",
    targetIds: ["instagram"],
    timeZone: "UTC",
    windows: [
      {
        id: "late",
        daysOfWeek: ["mon"],
        start: "22:00",
        end: "06:00",
      },
    ],
  });
  assert.equal(result.ok, true, JSON.stringify(result));
});

test("rejects a repeated target id", () => {
  const doc = example();
  doc.targetIds = ["instagram", "instagram"];
  assertRejected(doc, { code: "duplicate-target-id", path: "/targetIds/1" });
});

test("rejects a repeated window id", () => {
  const doc = example();
  doc.windows[1].id = "morning";
  assertRejected(doc, { code: "duplicate-id", path: "/windows/1/id" });
});

test("rejects a repeated day inside one window", () => {
  const doc = example();
  doc.windows[0].daysOfWeek = ["mon", "mon"];
  assertRejected(doc, { code: "duplicate-day", path: "/windows/0/daysOfWeek/1" });
});

test("windowContains covers same-day and overnight intervals", () => {
  const day = {
    id: "day",
    daysOfWeek: ["mon"],
    start: "09:00",
    end: "12:00",
  };
  assert.equal(windowContains(day, { day: "mon", minutes: 9 * 60 }), true);
  assert.equal(windowContains(day, { day: "mon", minutes: 12 * 60 }), false);
  assert.equal(windowContains(day, { day: "tue", minutes: 10 * 60 }), false);

  const night = {
    id: "night",
    daysOfWeek: ["mon"],
    start: "22:00",
    end: "06:00",
  };
  assert.equal(windowContains(night, { day: "mon", minutes: 23 * 60 }), true);
  assert.equal(windowContains(night, { day: "tue", minutes: 5 * 60 }), true);
  assert.equal(windowContains(night, { day: "tue", minutes: 6 * 60 }), false);
  assert.equal(windowContains(night, { day: "sun", minutes: 23 * 60 }), false);
});

test("isScheduleActive uses the schedule time zone", () => {
  const schedule = {
    schemaVersion: 1,
    id: "utc-morning",
    name: "UTC morning",
    blocklistId: "workday",
    targetIds: ["instagram"],
    timeZone: "UTC",
    windows: [
      {
        id: "morning",
        daysOfWeek: ["mon"],
        start: "09:00",
        end: "10:00",
      },
    ],
  };
  // Monday 09:30 UTC
  assert.equal(isScheduleActive(schedule, new Date("2026-03-02T09:30:00.000Z")), true);
  // Monday 10:00 UTC is exclusive
  assert.equal(isScheduleActive(schedule, new Date("2026-03-02T10:00:00.000Z")), false);
  // Sunday 09:30 UTC
  assert.equal(isScheduleActive(schedule, new Date("2026-03-01T09:30:00.000Z")), false);
});
