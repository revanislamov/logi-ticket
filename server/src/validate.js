const { invalid } = require("./errors");

const ID = /^[A-Za-z0-9_-]{1,128}$/;
const MAX_PHOTO = 700 * 1024;
const MAX_LOGO = 150 * 1024;

const has = (data, key) => data[key] !== undefined && data[key] !== null;

/** Sorğunun gövdəsi: obyekt olmalı, tanınmayan sahə olmamalıdır. */
function body(data, allowed) {
  if (data === null || typeof data !== "object" || Array.isArray(data)) throw invalid("data");
  for (const key of Object.keys(data)) if (!allowed.includes(key)) throw invalid(key);
  return data;
}

function text(data, key, { min = 0, max }) {
  const value = has(data, key) ? data[key] : "";
  if (typeof value !== "string") throw invalid(key);
  const out = value.trim();
  if (out.length < min || out.length > max) throw invalid(key);
  return out;
}

function id(data, key) {
  if (typeof data[key] !== "string" || !ID.test(data[key])) throw invalid(key);
  return data[key];
}

const optionalId = (data, key) => (has(data, key) ? id(data, key) : null);

function idList(data, key, max) {
  const value = has(data, key) ? data[key] : [];
  if (!Array.isArray(value) || value.length > max) throw invalid(key);
  for (const item of value) if (typeof item !== "string" || !ID.test(item)) throw invalid(key);
  return [...new Set(value)];
}

function bool(data, key) {
  if (typeof data[key] !== "boolean") throw invalid(key);
  return data[key];
}

const optionalBool = (data, key) => (has(data, key) ? bool(data, key) : null);

function oneOf(data, key, values) {
  if (!values.includes(data[key])) throw invalid(key);
  return data[key];
}

function password(data, key = "password") {
  const value = data[key];
  if (typeof value !== "string" || value.length < 8 || value.length > 128) throw invalid(key);
  return value;
}

/** Millisaniyə ilə vaxt, 2020-2100 arası. */
function optionalTime(data, key) {
  if (!has(data, key)) return null;
  const value = data[key];
  if (!Number.isInteger(value) || value < 1577836800000 || value > 4102444800000) throw invalid(key);
  return new Date(value);
}

/** Base64 şəkil: yalnız JPEG və PNG, ölçü və başlıq yoxlanır. */
function image(value, key, max) {
  if (typeof value !== "string" || value.length > Math.ceil(max / 3) * 4 + 4) throw invalid(key);
  const bytes = Buffer.from(value, "base64");
  const jpeg = bytes.length > 3 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff;
  const png = bytes.length > 8 && bytes.subarray(0, 8).toString("hex") === "89504e470d0a1a0a";
  if ((!jpeg && !png) || bytes.length > max) throw invalid(key);
  return bytes;
}

function photos(data, key, max) {
  const value = has(data, key) ? data[key] : [];
  if (!Array.isArray(value) || value.length > max) throw invalid(key);
  return value.map((item) => image(item, key, MAX_PHOTO));
}

/** Telefonun verdiyi yer: enlik, uzunluq və metrlə dəqiqlik. */
function optionalLocation(data, key) {
  if (!has(data, key)) return null;
  const value = data[key];
  if (typeof value !== "object" || Array.isArray(value)) throw invalid(key);
  const limits = { lat: [-90, 90], lng: [-180, 180], accuracy: [0, 1e6] };
  if (Object.keys(value).some((name) => !Object.hasOwn(limits, name))) throw invalid(key);
  for (const [name, [min, max]] of Object.entries(limits)) {
    if (!Number.isFinite(value[name]) || value[name] < min || value[name] > max) throw invalid(key);
  }
  return { lat: value.lat, lng: value.lng, accuracy: Math.round(value.accuracy) };
}

/** Xəritədən yalnız öz açarını oxuyur ("constructor" kimi adlar keçmir). */
const own = (map, key) => (Object.hasOwn(map, key) ? map[key] : undefined);

module.exports = {
  own, has, body, text, id, optionalId, idList, bool, optionalBool, oneOf, password, optionalTime,
  optionalLocation, image, photos, MAX_PHOTO, MAX_LOGO,
};
