module uim.gcp.helpers;

import std.digest.sha : sha256Of, SHA256;
import std.base64 : Base64;
import std.datetime.systime : Clock;
import std.format : format;
import std.json : JSONValue, JSONType, parseJSON;

public import uim.clouds.http : normalizePath, joinUrl, buildQuery;

ulong getCurrentTimestamp() {
  auto now = Clock.currTime();
  return now.toUnixTime();
}

string base64Encode(ubyte[] data) {
  return Base64.encode(data).idup;
}

string base64Decode(string data) {
  return cast(string) Base64.decode(data);
}

string createJWTHeader() {
  return base64Encode(cast(ubyte[])`{"alg":"RS256","typ":"JWT"}`);
}

string createJWTClaim(string clientEmail, string projectId, string oauthScope) {
  auto now = getCurrentTimestamp();
  auto exp = now + 3600; // 1 hour expiration

  auto claimJson = format(
    `{"iss":"%s","scope":"%s","aud":"https://oauth2.googleapis.com/token","exp":%d,"iat":%d}`,
    clientEmail,
    oauthScope,
    exp,
    now
  );

  return base64Encode(cast(ubyte[]) claimJson);
}

string createSignatureInput(string header, string claim) {
  return header ~ "." ~ claim;
}

unittest {
  assert(normalizePath("") == "/");
  assert(normalizePath("a/b") == "/a/b");
  assert(buildQuery(null) == "");
  assert(buildQuery(["label": "a & b"]) == "?label=a%20%26%20b");
}
