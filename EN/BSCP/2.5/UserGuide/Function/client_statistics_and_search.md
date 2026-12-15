# Client Statistics and Search

Client Management provides Client Statistics and Client Search. Use them to see whether connected clients have pulled the current release. For how to connect a client, see [Client Configuration](./client_configuration.md).

Both pages follow the project and environment selected at the top of the console. Select the project and environment first, then select the service.

## Client statistics

Client Statistics summarizes pull results for one service:

* Release distribution: how many clients have pulled each release
* Pull volume
* Distribution of client labels and annotations
* Client component type and version

The page is empty when no client has connected. Connect a Sidecar, node-management plugin, CLI, or SDK first, and check that `biz`, `project_key`, `env_name`, and `token` point at this service.

## Client search

Client Search lists individual clients. You can see:

* Client labels, which match the canary labels in [Group Management](./group_management.md)
* Client component type
* Client component version
* Whether the client is online

A client reports a heartbeat about every 15 seconds. If the server misses several heartbeat periods, the client is treated as offline.

You can also open Client Search from the service list or the service detail page.
