module uim.clouds.http;

import std.array : array;
import std.json : JSONValue, parseJSON;
import std.format : format;
import std.uri : encodeComponent;

string normalizePath(string path) {
  if (path.length == 0) {
    return "/";
  }
  return path[0] == '/' ? path : "/" ~ path;
}

string joinUrl(string baseUrl, string path) {
  if (baseUrl.length == 0) {
    return path;
  }

  if (baseUrl[$ - 1] == '/' && path.length > 0 && path[0] == '/') {
    return baseUrl[0 .. $ - 1] ~ path;
  }

  if (baseUrl[$ - 1] != '/' && (path.length == 0 || path[0] != '/')) {
    return baseUrl ~ "/" ~ path;
  }

  return baseUrl ~ path;
}

string buildQuery(string[string] query) {
  if (query is null || query.length == 0) {
    return "";
  }

  import std.algorithm : sort;
  string[] parts;
  foreach (key, value; query)
    parts ~= encodeComponent(key) ~ "=" ~ encodeComponent(value);
  import std.array : join;
  return "?" ~ parts.sort().array.join("&");
}

unittest {
  assert(normalizePath("") == "/");
  assert(normalizePath("a/b") == "/a/b");
  assert(buildQuery(null) == "");
  assert(buildQuery(["label": "a & b"]) == "?label=a%20%26%20b");
}

JSONValue decodeResponse(int status, lazy string content) {
  if (status < 200 || status >= 300)
    throw new Exception(format("Cloud request failed (HTTP %s)", status));
  auto body = content;
  return body.length ? parseJSON(body) : JSONValue.init;
}

unittest {
  import std.exception : assertThrown;
  import std.json : JSONType;
  assert(buildQuery(["z":"1", "a":"2"]) == "?a=2&z=1");
  assert(decodeResponse(204, "").type == JSONType.null_);
  assert(decodeResponse(200, `{"ok":1}`)["ok"].integer == 1);
  assertThrown!Exception(decodeResponse(200, "{"));
  bool read;
  string sensitive() { read = true; return "private"; }
  foreach (code; [301, 401, 403, 429, 500])
    assertThrown!Exception(decodeResponse(code, sensitive()));
  assert(!read);
}
