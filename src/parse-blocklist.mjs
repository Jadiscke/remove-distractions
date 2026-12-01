import schema from "../schema/blocklist.schema.json" with { type: "json" };

const defs = schema.$defs;
const appKind = defs.appTarget.properties.kind.const;
const webKind = defs.domainTarget.properties.kind.const;
const domainScope = defs.domainTarget.properties.scope.const;
const pageScope = defs.pageTarget.properties.scope.const;

const isSlug = matcher(defs.slug);
const isDisplayName = matcher(defs.displayName);
const isBundleId = matcher(defs.bundleId);
const isDomain = matcher(defs.domain);
const isUrlPrefix = matcher(defs.urlPrefix);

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

function checkBundleIds(value, path, errors) {
  const def = defs.appTarget.properties.bundleIds;
  if (!isObject(value)) {
    errors.push(issue(path, "schema"));
    return;
  }
  checkClosed(value, def, path, errors);
  const platforms = Object.keys(def.properties);
  let count = 0;
  for (const platform of platforms) {
    if (!Object.hasOwn(value, platform)) continue;
    count += 1;
    checkString(value[platform], isBundleId, pointer(path, platform), errors);
  }
  if (count < def.minProperties) errors.push(issue(path, "schema"));
}

function checkDomains(value, path, errors) {
  const def = defs.domainTarget.properties.domains;
  if (!Array.isArray(value)) {
    errors.push(issue(path, "schema"));
    return;
  }
  if (value.length < def.minItems) {
    errors.push(issue(path, "schema"));
    return;
  }
  value.forEach((domain, index) => {
    checkString(domain, isDomain, pointer(path, index), errors);
  });
}

function checkTarget(target, path, errors) {
  if (!isObject(target)) {
    errors.push(issue(path, "schema"));
    return;
  }

  let def = null;
  if (target.kind === appKind) def = defs.appTarget;
  else if (target.kind === webKind && target.scope === domainScope) def = defs.domainTarget;
  else if (target.kind === webKind && target.scope === pageScope) def = defs.pageTarget;

  if (!def) {
    const key = target.kind === webKind ? "scope" : "kind";
    errors.push(issue(pointer(path, key), "schema"));
    return;
  }

  checkClosed(target, def, path, errors);
  if (Object.hasOwn(target, "id")) checkString(target.id, isSlug, pointer(path, "id"), errors);
  if (Object.hasOwn(target, "displayName")) {
    checkString(target.displayName, isDisplayName, pointer(path, "displayName"), errors);
  }
  if (def === defs.appTarget && Object.hasOwn(target, "bundleIds")) {
    checkBundleIds(target.bundleIds, pointer(path, "bundleIds"), errors);
  }
  if (def === defs.domainTarget && Object.hasOwn(target, "domains")) {
    checkDomains(target.domains, pointer(path, "domains"), errors);
  }
  if (def === defs.pageTarget && Object.hasOwn(target, "urlPrefix")) {
    checkString(target.urlPrefix, isUrlPrefix, pointer(path, "urlPrefix"), errors);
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
  if (!Object.hasOwn(data, "targets")) return;
  if (!Array.isArray(data.targets)) {
    errors.push(issue("/targets", "schema"));
    return;
  }
  data.targets.forEach((target, index) => checkTarget(target, `/targets/${index}`, errors));
}

function noteDuplicate(seen, value, path, code, errors) {
  if (seen.has(value)) errors.push(issue(path, code));
  seen.add(value);
}

function duplicateErrors(doc) {
  const errors = [];
  const ids = new Set();
  const ios = new Set();
  const macos = new Set();
  const domains = new Set();
  const pages = new Set();
  doc.targets.forEach((target, index) => {
    noteDuplicate(ids, target.id, `/targets/${index}/id`, "duplicate-id", errors);
    if (target.kind === appKind) {
      if (Object.hasOwn(target.bundleIds, "ios")) {
        noteDuplicate(ios, target.bundleIds.ios, `/targets/${index}/bundleIds/ios`, "duplicate-bundle-id", errors);
      }
      if (Object.hasOwn(target.bundleIds, "macos")) {
        noteDuplicate(
          macos,
          target.bundleIds.macos,
          `/targets/${index}/bundleIds/macos`,
          "duplicate-bundle-id",
          errors,
        );
      }
      return;
    }
    if (target.scope === domainScope) {
      target.domains.forEach((domain, domainIndex) => {
        noteDuplicate(
          domains,
          domain,
          `/targets/${index}/domains/${domainIndex}`,
          "duplicate-domain",
          errors,
        );
      });
      return;
    }
    noteDuplicate(pages, target.urlPrefix, `/targets/${index}/urlPrefix`, "duplicate-url-prefix", errors);
  });
  return errors;
}

/**
 * Path match helper for page targets.
 * A visit matches when scheme and host match the prefix, and the path equals
 * the prefix path or starts with the prefix path plus "/".
 */
export function pagePrefixMatches(visitUrl, urlPrefix) {
  const visit = new URL(visitUrl);
  visit.hash = "";
  const prefix = new URL(urlPrefix);
  if (visit.protocol !== prefix.protocol || visit.host !== prefix.host) return false;
  const visitPath = visit.pathname;
  const prefixPath =
    prefix.pathname.length > 1 && prefix.pathname.endsWith("/")
      ? prefix.pathname.slice(0, -1)
      : prefix.pathname;
  return visitPath === prefixPath || visitPath.startsWith(`${prefixPath}/`);
}

export function parseBlocklist(input) {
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
