module uim.google.distributedcloud.helpers;

import std.format : format;

public import uim.clouds.http : normalizePath, joinUrl, buildQuery;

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
