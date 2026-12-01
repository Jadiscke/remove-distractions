import schema from "../schema/hard-unlock.schema.json" with { type: "json" };

const defs = schema.$defs;

const isSlug = matcher(defs.slug);
const isDisplayName = matcher(defs.displayName);
const isPhrase = matcher(defs.phrase);

const DEFAULT_TYPING_PHRASE =
  "I am choosing to open {app} instead of staying focused on {objective}.";

function matcher(def) {
  const pattern = new RegExp(def.pattern);
  return (value) => {
    if (typeof value !== "string") return false;
    if (typeof def.minLength === "number" && value.length < def.minLength) return false;
    if (typeof def.maxLength === "number" && value.length > def.maxLength) return false;
    return pattern.test(value);
  };
}

function issue(path, code) {
  return { path, code };
}

function pointer(base, key) {
  const token = String(key).replaceAll("~", "~0").replaceAll("/", "~1");
  return `${base}/${token}`;
}

function isObject(value) {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

function checkClosed(value, def, path, errors) {
  const allowed = new Set(Object.keys(def.properties));
  for (const key of Object.keys(value)) {
    if (!allowed.has(key)) errors.push(issue(pointer(path, key), "schema"));
  }
  for (const key of def.required ?? []) {
    if (!Object.hasOwn(value, key)) errors.push(issue(pointer(path, key), "schema"));
  }
}

function checkString(value, ok, path, errors) {
  if (!ok(value)) errors.push(issue(path, "schema"));
}

function isIntegerInRange(value, minimum, maximum) {
  return Number.isInteger(value) && value >= minimum && value <= maximum;
}

function checkChallenge(challenge, path, errors) {
  if (!isObject(challenge)) {
    errors.push(issue(path, "schema"));
    return;
  }
  if (!Object.hasOwn(challenge, "kind") || typeof challenge.kind !== "string") {
    errors.push(issue(pointer(path, "kind"), "schema"));
    return;
  }
  switch (challenge.kind) {
    case "delay": {
      checkClosed(challenge, defs.delayChallenge, path, errors);
      if (
        Object.hasOwn(challenge, "seconds") &&
        !isIntegerInRange(
          challenge.seconds,
          defs.delayChallenge.properties.seconds.minimum,
          defs.delayChallenge.properties.seconds.maximum,
        )
      ) {
        errors.push(issue(pointer(path, "seconds"), "schema"));
      }
      break;
    }
    case "typing": {
      checkClosed(challenge, defs.typingChallenge, path, errors);
      if (Object.hasOwn(challenge, "phrase")) {
        checkString(challenge.phrase, isPhrase, pointer(path, "phrase"), errors);
      }
      break;
    }
    case "steps": {
      checkClosed(challenge, defs.stepsChallenge, path, errors);
      if (
        Object.hasOwn(challenge, "count") &&
        !isIntegerInRange(
          challenge.count,
          defs.stepsChallenge.properties.count.minimum,
          defs.stepsChallenge.properties.count.maximum,
        )
      ) {
        errors.push(issue(pointer(path, "count"), "schema"));
      }
      break;
    }
    default:
      errors.push(issue(pointer(path, "kind"), "schema"));
  }
}

function checkGrace(grace, path, errors) {
  if (!isObject(grace)) {
    errors.push(issue(path, "schema"));
    return;
  }
  checkClosed(grace, defs.grace, path, errors);
  if (
    Object.hasOwn(grace, "seconds") &&
    !isIntegerInRange(
      grace.seconds,
      defs.grace.properties.seconds.minimum,
      defs.grace.properties.seconds.maximum,
    )
  ) {
    errors.push(issue(pointer(path, "seconds"), "schema"));
  }
}

function checkRoot(data, errors) {
  if (!isObject(data)) {
    errors.push(issue("", "schema"));
    return;
  }
  checkClosed(data, schema, "", errors);
  if (Object.hasOwn(data, "schemaVersion") && data.schemaVersion !== schema.properties.schemaVersion.const) {
    errors.push(issue("/schemaVersion", "schema"));
  }
  if (Object.hasOwn(data, "id")) checkString(data.id, isSlug, "/id", errors);
  if (Object.hasOwn(data, "name")) checkString(data.name, isDisplayName, "/name", errors);
  if (Object.hasOwn(data, "scheduleId")) checkString(data.scheduleId, isSlug, "/scheduleId", errors);
  if (Object.hasOwn(data, "allowUnlockAllTargets") && typeof data.allowUnlockAllTargets !== "boolean") {
    errors.push(issue("/allowUnlockAllTargets", "schema"));
  }
  if (Object.hasOwn(data, "grace")) checkGrace(data.grace, "/grace", errors);
  if (!Object.hasOwn(data, "challenges")) return;
  if (!Array.isArray(data.challenges)) {
    errors.push(issue("/challenges", "schema"));
    return;
  }
  if (data.challenges.length < schema.properties.challenges.minItems) {
    errors.push(issue("/challenges", "schema"));
    return;
  }
  data.challenges.forEach((challenge, index) => checkChallenge(challenge, `/challenges/${index}`, errors));
}

/**
 * Normalize typing input the same way unlock UI should before exact match.
 */
export function normalizeUnlockPhrase(phrase) {
  return String(phrase).trim().replace(/\s+/g, " ");
}

/**
 * Substitute {app} and {objective} placeholders in a typing phrase template.
 */
export function renderUnlockPhrase(template, { app, objective } = {}) {
  return normalizeUnlockPhrase(
    String(template)
      .replaceAll("{app}", app ?? "")
      .replaceAll("{objective}", objective ?? ""),
  );
}

/**
 * Absolute expiry for a successful unlock. Grace continues across window gaps.
 */
export function overrideExpiresAt(grantedAt, graceSeconds) {
  const granted = grantedAt instanceof Date ? grantedAt.getTime() : Number(grantedAt);
  return new Date(granted + graceSeconds * 1000);
}

/**
 * Built-in policy when no hard-unlock document cites the schedule.
 */
export function defaultHardUnlockPolicy(scheduleId = "default") {
  return {
    schemaVersion: 1,
    id: `${scheduleId}-unlock`,
    name: "Default unlock",
    scheduleId,
    challenges: [
      { kind: "delay", seconds: 60 },
      { kind: "typing", phrase: DEFAULT_TYPING_PHRASE },
    ],
    grace: { seconds: 900 },
    allowUnlockAllTargets: true,
  };
}

export function parseHardUnlock(input) {
  let data = input;
  if (typeof input === "string") {
    try {
      data = JSON.parse(input);
    } catch {
      return { ok: false, errors: [issue("", "json")] };
    }
  }

  const errors = [];
  checkRoot(data, errors);
  if (errors.length > 0) return { ok: false, errors };

  return { ok: true, value: structuredClone(data) };
}
