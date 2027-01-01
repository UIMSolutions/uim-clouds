module uim.azure.resources;

import std.json : JSONValue;
import std.format : format;

import uim.azure.client;
import uim.azure.config;

JSONValue listSubscriptions(AzureClient client) {
  auto apiVersion = client.config.apiVersion;
  return client.get("subscriptions", ["api-version": apiVersion]);
}

JSONValue listResourceGroups(AzureClient client) {
  auto apiVersion = client.config.apiVersion;
  auto subscriptionId = client.config.subscriptionId;
  auto path = format("subscriptions/%s/resourcegroups", subscriptionId);
  return client.get(path, ["api-version": apiVersion]);
}

JSONValue listResources(AzureClient client, string resourceGroup) {
  auto apiVersion = client.config.apiVersion;
  auto subscriptionId = client.config.subscriptionId;
  auto path = format("subscriptions/%s/resourcegroups/%s/resources", subscriptionId, resourceGroup);
  return client.get(path, ["api-version": apiVersion]);
}

JSONValue getResource(AzureClient client, string resourceId) {
  auto apiVersion = client.config.apiVersion;
  return client.get(resourceId, ["api-version": apiVersion]);
}
