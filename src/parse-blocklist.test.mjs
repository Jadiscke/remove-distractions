import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";
import schema from "../schema/blocklist.schema.json" with { type: "json" };
import { pagePrefixMatches, parseBlocklist } from "./parse-blocklist.mjs";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const examplePath = join(root, "examples", "workday.blocklist.json");

function exampleText() {
  return readFileSync(examplePath, "utf8");
}

function example() {
  return JSON.parse(exampleText());
}

function assertRejected(value, expected) {
  const result = parseBlocklist(value);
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
  sameMembers(schema.required, ["schemaVersion", "id", "name", "targets"]);
  sameMembers(Object.keys(schema.properties), ["schemaVersion", "id", "name", "targets"]);
  assert.equal(schema.$defs.appTarget.additionalProperties, false);
  assert.equal(schema.$defs.domainTarget.additionalProperties, false);
  assert.equal(schema.$defs.pageTarget.additionalProperties, false);
  assert.equal(schema.$defs.appTarget.properties.kind.const, "app");
  assert.equal(schema.$defs.domainTarget.properties.kind.const, "web");
  assert.equal(schema.$defs.pageTarget.properties.kind.const, "web");
  assert.equal(schema.$defs.domainTarget.properties.scope.const, "domain");
  assert.equal(schema.$defs.pageTarget.properties.scope.const, "page");
  assert.equal(schema.$defs.appTarget.properties.bundleIds.minProperties, 1);
  assert.equal(schema.$defs.domainTarget.properties.domains.minItems, 1);
  sameMembers(Object.keys(schema.$defs.appTarget.properties.bundleIds.properties), ["ios", "macos"]);
  sameMembers(schema.$defs.appTarget.required, ["kind", "id", "displayName", "bundleIds"]);
  sameMembers(schema.$defs.domainTarget.required, ["kind", "id", "displayName", "scope", "domains"]);
  sameMembers(schema.$defs.pageTarget.required, ["kind", "id", "displayName", "scope", "urlPrefix"]);
});

test("the example file is a valid blocklist", () => {
  const result = parseBlocklist(exampleText());
  assert.equal(result.ok, true, JSON.stringify(result));
  if (!result.ok) return;
  assert.equal(result.value.schemaVersion, 1);
  assert.equal(result.value.id, "workday");
  assert.deepEqual(
    result.value.targets.map((target) => target.id),
    ["instagram", "slack", "reddit", "youtube", "youtube-shorts"],
  );
  assert.equal(result.value.targets[1].bundleIds.macos, "com.tinyspeck.slackmacgap");
  assert.deepEqual(result.value.targets[2].domains, ["reddit.com", "redd.it"]);
  assert.deepEqual(result.value.targets[3].domains, [
    "youtube.com",
    "youtu.be",
    "youtube-nocookie.com",
  ]);
  assert.equal(result.value.targets[4].urlPrefix, "https://www.youtube.com/shorts");
});

test("an object input parses to a copy", () => {
  const input = example();
  const result = parseBlocklist(input);
  assert.equal(result.ok, true, JSON.stringify(result));
  if (!result.ok) return;
  result.value.name = "Changed";
  result.value.targets.pop();
  assert.equal(input.name, "Workday");
  assert.equal(input.targets.length, 5);
});

test("an empty target list is valid", () => {
  const result = parseBlocklist({
    schemaVersion: 1,
    id: "empty",
    name: "Empty",
    targets: [],
  });
  assert.equal(result.ok, true, JSON.stringify(result));
});

test("the same bundle id may appear on iOS and Mac of different targets", () => {
  const result = parseBlocklist({
    schemaVersion: 1,
    id: "shared-id",
    name: "Shared id",
    targets: [
      {
        kind: "app",
        id: "ios-app",
        displayName: "iOS app",
        bundleIds: { ios: "com.example.shared" },
      },
      {
        kind: "app",
        id: "mac-app",
        displayName: "Mac app",
        bundleIds: { macos: "com.example.shared" },
      },
    ],
  });
  assert.equal(result.ok, true, JSON.stringify(result));
});

test("rejects text that is not JSON", () => {
  assert.deepEqual(parseBlocklist("{"), {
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

test("rejects a schedule field", () => {
  const doc = example();
  doc.schedules = [];
  assertRejected(doc, { code: "schema", path: "/schedules" });
});

test("rejects a hard unlock field", () => {
  const doc = example();
  doc.hardUnlock = { holdSeconds: 30 };
  assertRejected(doc, { code: "schema", path: "/hardUnlock" });
});

test("rejects a missing required field", () => {
  const missingName = example();
  delete missingName.name;
  assertRejected(missingName, { code: "schema", path: "/name" });

  const missingDisplayName = example();
  delete missingDisplayName.targets[0].displayName;
  assertRejected(missingDisplayName, { code: "schema", path: "/targets/0/displayName" });

  assertRejected(
    {
      schemaVersion: 1,
      id: "focus",
      name: "Focus",
      targets: [{ kind: "web", id: "reddit", displayName: "Reddit", scope: "domain" }],
    },
    { code: "schema", path: "/targets/0/domains" },
  );
});

test("rejects an unknown target kind", () => {
  const doc = example();
  doc.targets[0].kind = "category";
  assertRejected(doc, { code: "schema", path: "/targets/0/kind" });
});

test("allows a domain and a page on the same site", () => {
  const result = parseBlocklist({
    schemaVersion: 1,
    id: "overlap",
    name: "Overlap",
    targets: [
      {
        kind: "web",
        id: "youtube",
        displayName: "YouTube",
        scope: "domain",
        domains: ["youtube.com"],
      },
      {
        kind: "web",
        id: "youtube-shorts",
        displayName: "YouTube Shorts",
        scope: "page",
        urlPrefix: "https://www.youtube.com/shorts",
      },
    ],
  });
  assert.equal(result.ok, true, JSON.stringify(result));
});

test("rejects an app with no bundle id", () => {
  assertRejected(
    {
      schemaVersion: 1,
      id: "focus",
      name: "Focus",
      targets: [
        {
          kind: "app",
          id: "instagram",
          displayName: "Instagram",
          bundleIds: {},
        },
      ],
    },
    { code: "schema", path: "/targets/0/bundleIds" },
  );
});

test("rejects an unknown platform key", () => {
  const doc = example();
  doc.targets[0].bundleIds.watchos = "com.burbn.instagram";
  assertRejected(doc, { code: "schema", path: "/targets/0/bundleIds/watchos" });
});

test("rejects a domain target that also has a URL prefix", () => {
  const doc = example();
  doc.targets[2].urlPrefix = "https://reddit.com";
  assertRejected(doc, { code: "schema", path: "/targets/2/urlPrefix" });
});

test("rejects a page target that also has domains", () => {
  const doc = example();
  doc.targets[4].domains = ["youtube.com"];
  assertRejected(doc, { code: "schema", path: "/targets/4/domains" });
});

test("rejects an uppercase domain", () => {
  const doc = example();
  doc.targets[2].domains = ["Reddit.com"];
  assertRejected(doc, { code: "schema", path: "/targets/2/domains/0" });
});

test("rejects an empty domains array", () => {
  const doc = example();
  doc.targets[2].domains = [];
  assertRejected(doc, { code: "schema", path: "/targets/2/domains" });
});

test("rejects a URL prefix with a fragment", () => {
  const doc = example();
  doc.targets[4].urlPrefix = "https://www.youtube.com/shorts#top";
  assertRejected(doc, { code: "schema", path: "/targets/4/urlPrefix" });
});

test("rejects a repeated target id", () => {
  const doc = example();
  doc.targets[1].id = "instagram";
  assertRejected(doc, { code: "duplicate-id", path: "/targets/1/id" });
});

test("rejects a repeated iOS bundle id", () => {
  const doc = example();
  doc.targets[1].bundleIds.ios = "com.burbn.instagram";
  assertRejected(doc, { code: "duplicate-bundle-id", path: "/targets/1/bundleIds/ios" });
});

test("rejects a repeated domain across targets", () => {
  const doc = example();
  doc.targets.push({
    kind: "web",
    id: "reddit-again",
    displayName: "Reddit again",
    scope: "domain",
    domains: ["reddit.com"],
  });
  assertRejected(doc, { code: "duplicate-domain", path: "/targets/5/domains/0" });
});

test("rejects a repeated domain inside one target", () => {
  const doc = example();
  doc.targets[2].domains = ["reddit.com", "reddit.com"];
  assertRejected(doc, { code: "duplicate-domain", path: "/targets/2/domains/1" });
});

test("rejects a repeated URL prefix", () => {
  const doc = example();
  doc.targets.push({
    kind: "web",
    id: "shorts-again",
    displayName: "Shorts again",
    scope: "page",
    urlPrefix: "https://www.youtube.com/shorts",
  });
  assertRejected(doc, { code: "duplicate-url-prefix", path: "/targets/5/urlPrefix" });
});

test("pagePrefixMatches uses a path segment boundary", () => {
  const prefix = "https://www.youtube.com/shorts";
  assert.equal(pagePrefixMatches("https://www.youtube.com/shorts", prefix), true);
  assert.equal(pagePrefixMatches("https://www.youtube.com/shorts/abc", prefix), true);
  assert.equal(pagePrefixMatches("https://www.youtube.com/shorts?x=1", prefix), true);
  assert.equal(pagePrefixMatches("https://www.youtube.com/shortcake", prefix), false);
  assert.equal(pagePrefixMatches("https://m.youtube.com/shorts", prefix), false);
});
