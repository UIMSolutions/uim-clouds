module uim.aws.resources;

import std.json : JSONValue;

import uim.aws.client;
import uim.aws.config;

// EC2 Operations

JSONValue describeInstances(AWSClient client) {
  return client.ec2DescribeInstances();
}

JSONValue describeSecurityGroups(AWSClient client) {
  auto query = ["Action": "DescribeSecurityGroups", "Version": "2016-11-15"];
  return client.get("", query);
}

JSONValue describeVolumes(AWSClient client) {
  auto query = ["Action": "DescribeVolumes", "Version": "2016-11-15"];
  return client.get("", query);
}

// S3 Operations

JSONValue listBuckets(AWSClient client) {
  return client.get("/", null);
}

JSONValue listObjects(AWSClient client, string bucket, string prefix = "") {
  auto query = prefix.length > 0 ? ["prefix": prefix] : null;
  return client.get("/" ~ bucket, query);
}
