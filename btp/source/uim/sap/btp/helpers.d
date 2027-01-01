module uim.sap.btp.helpers;

import std.base64 : Base64;
import std.format : format;
import std.conv : to;

public import uim.clouds.http : normalizePath, joinUrl, buildQuery;

string encodeBasicAuth(string username, string password) {
  auto credentials = username ~ ":" ~ password;
  auto encoded = Base64.encode(cast(ubyte[]) credentials);
  return "Basic " ~ encoded.idup;
}

string getBearerToken(string token) {
  return "Bearer " ~ token;
}

string createServicePath(string service, string path) {
  if (service.length == 0) {
    return path;
  }
  return "/" ~ service ~ path;
}

unittest {
  assert(normalizePath("") == "/");
  assert(normalizePath("a/b") == "/a/b");
  assert(buildQuery(null) == "");
  assert(buildQuery(["label": "a & b"]) == "?label=a%20%26%20b");
}
