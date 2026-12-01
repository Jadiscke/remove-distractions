import schema from "../schema/schedule.schema.json" with { type: "json" };

const defs = schema.$defs;
const dayValues = defs.dayOfWeek.enum;

const isSlug = matcher(defs.slug);
const isDisplayName = matcher(defs.displayName);
const isClockTime = matcher(defs.clockTime);

const dayIndex = new Map(dayValues.map((day, index) => [day, index]));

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

function isTimeZone(value) {
  if (typeof value !== "string") return false;
  if (value.length < defs.timeZone.minLength || value.length > defs.timeZone.maxLength) {
    return false;
  }
  try {
    Intl.DateTimeFormat(undefined, { timeZone: value });
    return true;
  } catch {
    return false;
  }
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

function parseMinutes(clock) {
  const hours = Number(clock.slice(0, 2));
  const minutes = Number(clock.slice(3, 5));
  return hours * 60 + minutes;
}

function checkDaysOfWeek(value, path, errors) {
  const def = defs.window.properties.daysOfWeek;
  if (!Array.isArray(value)) {
    errors.push(issue(path, "schema"));
    return;
  }
  if (value.length < def.minItems) {
    errors.push(issue(path, "schema"));
    return;
  }
  value.forEach((day, index) => {
    if (!dayValues.includes(day)) errors.push(issue(pointer(path, index), "schema"));
  });
}

function checkWindow(window, path, errors) {
  if (!isObject(window)) {
    errors.push(issue(path, "schema"));
    return;
  }
  checkClosed(window, defs.window, path, errors);
  if (Object.hasOwn(window, "id")) checkString(window.id, isSlug, pointer(path, "id"), errors);
  if (Object.hasOwn(window, "daysOfWeek")) {
    checkDaysOfWeek(window.daysOfWeek, pointer(path, "daysOfWeek"), errors);
  }
  if (Object.hasOwn(window, "start")) {
    checkString(window.start, isClockTime, pointer(path, "start"), errors);
  }
  if (Object.hasOwn(window, "end")) {
    checkString(window.end, isClockTime, pointer(path, "end"), errors);
  }
  if (
    Object.hasOwn(window, "start") &&
    Object.hasOwn(window, "end") &&
    isClockTime(window.start) &&
    isClockTime(window.end) &&
    window.start === window.end
  ) {
    errors.push(issue(pointer(path, "end"), "schema"));
  }
}

function checkTargetIds(value, path, errors) {
  const def = schema.properties.targetIds;
  if (!Array.isArray(value)) {
    errors.push(issue(path, "schema"));
    return;
  }
  if (value.length < def.minItems) {
    errors.push(issue(path, "schema"));
    return;
  }
  value.forEach((id, index) => {
    checkString(id, isSlug, pointer(path, index), errors);
  });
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
  if (Object.hasOwn(data, "blocklistId")) checkString(data.blocklistId, isSlug, "/blocklistId", errors);
  if (Object.hasOwn(data, "timeZone") && !isTimeZone(data.timeZone)) {
    errors.push(issue("/timeZone", "schema"));
  }
  if (Object.hasOwn(data, "targetIds")) checkTargetIds(data.targetIds, "/targetIds", errors);
  if (!Object.hasOwn(data, "windows")) return;
  if (!Array.isArray(data.windows)) {
    errors.push(issue("/windows", "schema"));
    return;
  }
  if (data.windows.length < schema.properties.windows.minItems) {
    errors.push(issue("/windows", "schema"));
    return;
  }
  data.windows.forEach((window, index) => checkWindow(window, `/windows/${index}`, errors));
}

function noteDuplicate(seen, value, path, code, errors) {
  if (seen.has(value)) errors.push(issue(path, code));
  seen.add(value);
}

function duplicateErrors(doc) {
  const errors = [];
  const targetIds = new Set();
  const windowIds = new Set();
  doc.targetIds.forEach((id, index) => {
    noteDuplicate(targetIds, id, `/targetIds/${index}`, "duplicate-target-id", errors);
  });
  doc.windows.forEach((window, index) => {
    noteDuplicate(windowIds, window.id, `/windows/${index}/id`, "duplicate-id", errors);
    const days = new Set();
    window.daysOfWeek.forEach((day, dayIndexValue) => {
      noteDuplicate(
        days,
        day,
        `/windows/${index}/daysOfWeek/${dayIndexValue}`,
        "duplicate-day",
        errors,
      );
    });
  });
  return errors;
}

function localParts(date, timeZone) {
  const parts = new Intl.DateTimeFormat("en-US", {
    timeZone,
    weekday: "short",
    hour: "2-digit",
    minute: "2-digit",
    hourCycle: "h23",
  }).formatToParts(date);
  const read = (type) => parts.find((part) => part.type === type)?.value;
  const weekdayMap = {
    Mon: "mon",
    Tue: "tue",
    Wed: "wed",
    Thu: "thu",
    Fri: "fri",
    Sat: "sat",
    Sun: "sun",
  };
  const day = weekdayMap[read("weekday")];
  const hour = Number(read("hour"));
  const minute = Number(read("minute"));
  return { day, minutes: hour * 60 + minute };
}

function previousDay(day) {
  const index = dayIndex.get(day);
  return dayValues[(index + 6) % 7];
}

/**
 * Returns true when the window covers the local weekday and minutes.
 * Overnight windows use daysOfWeek as the start day.
 */
export function windowContains(window, { day, minutes }) {
  const start = parseMinutes(window.start);
  const end = parseMinutes(window.end);
  if (start < end) {
    return window.daysOfWeek.includes(day) && minutes >= start && minutes < end;
  }
  if (window.daysOfWeek.includes(day) && minutes >= start) return true;
  return window.daysOfWeek.includes(previousDay(day)) && minutes < end;
}

export function isScheduleActive(schedule, date = new Date()) {
  const local = localParts(date, schedule.timeZone);
  return schedule.windows.some((window) => windowContains(window, local));
}

function zonedInstant(timeZone, year, monthIndex, day, hour, minute) {
  const utcGuess = Date.UTC(year, monthIndex, day, hour, minute, 0);
  const parts = new Intl.DateTimeFormat("en-US", {
    timeZone,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    hourCycle: "h23",
  }).formatToParts(new Date(utcGuess));
  const read = (type) => Number(parts.find((part) => part.type === type)?.value);
  const asUTC = Date.UTC(read("year"), read("month") - 1, read("day"), read("hour"), read("minute"), 0);
  return new Date(utcGuess - (asUTC - utcGuess));
}

function mondayOnOrBefore(date, timeZone) {
  const parts = new Intl.DateTimeFormat("en-US", {
    timeZone,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    weekday: "short",
  }).formatToParts(date);
  const read = (type) => parts.find((part) => part.type === type)?.value;
  const weekdayMap = { Mon: 0, Tue: 1, Wed: 2, Thu: 3, Fri: 4, Sat: 5, Sun: 6 };
  const offset = weekdayMap[read("weekday")];
  const year = Number(read("year"));
  const monthIndex = Number(read("month")) - 1;
  const day = Number(read("day")) - offset;
  return zonedInstant(timeZone, year, monthIndex, day, 0, 0);
}

function addLocalDays(instant, timeZone, days) {
  const parts = new Intl.DateTimeFormat("en-US", {
    timeZone,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(instant);
  const read = (type) => Number(parts.find((part) => part.type === type)?.value);
  return zonedInstant(timeZone, read("year"), read("month") - 1, read("day") + days, 0, 0);
}

function clockOnDay(dayStart, timeZone, clock) {
  const parts = new Intl.DateTimeFormat("en-US", {
    timeZone,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(dayStart);
  const read = (type) => Number(parts.find((part) => part.type === type)?.value);
  const hours = Number(clock.slice(0, 2));
  const minutes = Number(clock.slice(3, 5));
  return zonedInstant(timeZone, read("year"), read("month") - 1, read("day"), hours, minutes);
}

/**
 * Absolute half-open intervals for one local week that contains `around`.
 */
function absoluteIntervalsForWeek(schedule, around = new Date("2026-03-02T12:00:00.000Z")) {
  const weekStart = mondayOnOrBefore(around, schedule.timeZone);
  const intervals = [];
  for (const window of schedule.windows) {
    for (const day of window.daysOfWeek) {
      const dayOffset = dayIndex.get(day);
      if (dayOffset === undefined) continue;
      const startDay = addLocalDays(weekStart, schedule.timeZone, dayOffset);
      const start = clockOnDay(startDay, schedule.timeZone, window.start);
      const startMinutes = parseMinutes(window.start);
      const endMinutes = parseMinutes(window.end);
      let end;
      if (startMinutes < endMinutes) {
        end = clockOnDay(startDay, schedule.timeZone, window.end);
      } else {
        const nextDay = addLocalDays(startDay, schedule.timeZone, 1);
        end = clockOnDay(nextDay, schedule.timeZone, window.end);
      }
      if (start.getTime() < end.getTime()) {
        intervals.push({ start: start.getTime(), end: end.getTime() });
      }
    }
  }
  return intervals.sort((a, b) => a.start - b.start || a.end - b.end);
}

function intervalsOverlap(left, right) {
  return left.start < right.end && right.start < left.end;
}

/**
 * v1 forbids overlapping schedules. Returns one record per overlapping pair
 * (sorted by id) found in a representative local week.
 */
export function findScheduleOverlaps(schedules, around = new Date("2026-03-02T12:00:00.000Z")) {
  const byId = [...schedules].sort((a, b) => a.id.localeCompare(b.id));
  const intervalsById = new Map(
    byId.map((schedule) => [schedule.id, absoluteIntervalsForWeek(schedule, around)]),
  );
  const overlaps = [];
  for (let i = 0; i < byId.length; i += 1) {
    for (let j = i + 1; j < byId.length; j += 1) {
      const left = byId[i];
      const right = byId[j];
      const leftIntervals = intervalsById.get(left.id) ?? [];
      const rightIntervals = intervalsById.get(right.id) ?? [];
      const hit = leftIntervals.some((a) => rightIntervals.some((b) => intervalsOverlap(a, b)));
      if (hit) overlaps.push({ leftId: left.id, rightId: right.id });
    }
  }
  return overlaps;
}

export function parseSchedule(input) {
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

  const duplicates = duplicateErrors(data);
  if (duplicates.length > 0) return { ok: false, errors: duplicates };

  return { ok: true, value: structuredClone(data) };
}
