module uim.azure.client;

import std.json : JSONValue, JSONType, parseJSON;
import std.format : format;
import vibe.http.client : requestHTTP, HTTPClientResponse;
import vibe.http.common : HTTPMethod;
import vibe.stream.operations : readAllUTF8;

import uim.azure.config;
import uim.azure.helpers;

class AzureClient {
  private AzureConfig cfg;

  this(AzureConfig cfg) {
    this.cfg = cfg;
  }

  @property AzureConfig config() {
    return cfg;
  }

  JSONValue get(string path, string[string] query = null) {
    return requestJson(HTTPMethod.GET, path, query, JSONValue(null));
  }

  JSONValue post(string path, string[string] query, JSONValue body) {
    return requestJson(HTTPMethod.POST, path, query, body);
  }

  private JSONValue requestJson(HTTPMethod method, string path, string[string] query, JSONValue body) {

    auto url = joinUrl(cfg.baseUrl, normalizePath(path)) ~ buildQuery(query);

    auto response = requestHTTP(url, (scope req) {
      req.method = method;
      req.headers["Authorization"] = "Bearer " ~ cfg.accessToken;
      req.headers["Content-Type"] = "application/json";

      if (body.type != JSONType.null_) {
        auto payload = body.toString();
        req.writeBody(payload);
      }
    });

    if (response.statusCode < 200 || response.statusCode >= 300)
      throw new Exception(format("Cloud request failed (HTTP %s)", response.statusCode));
    auto content = response.bodyReader.readAllUTF8();
    if (content.length == 0) {
      return JSONValue(null);
    }
    return parseJSON(content);
  }
}
