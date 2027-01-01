module uim.google.distributedcloud.helpers;

import std.array : appender;
import std.uri : encodeComponent;
import std.format : format;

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

  auto result = appender!string();
  bool first = true;
  foreach (key, value; query) {
    if (first) {
      result.put('?');
      first = false;
    } else {
      result.put('&');
    }
    result.put(encodeComponent(key));
    result.put('=');
    result.put(encodeComponent(value));
  }
  return result.data;
}

string buildResourcePath(string projectId, string location, string resource) {
  if (location.length > 0) {
    return format("projects/%s/locations/%s/%s", projectId, location, resource);
  }
  return format("projects/%s/%s", projectId, resource);
}

unittest {
  assert(normalizePath("") == "/");
  assert(normalizePath("a/b") == "/a/b");
  assert(buildQuery(null) == "");
  assert(buildQuery(["label": "a & b"]) == "?label=a%20%26%20b");
}
