module uim.azure.helpers;


public import uim.clouds.http : normalizePath, joinUrl, buildQuery;

unittest {
  assert(normalizePath("") == "/");
  assert(normalizePath("a/b") == "/a/b");
  assert(buildQuery(null) == "");
  assert(buildQuery(["label": "a & b"]) == "?label=a%20%26%20b");
}
