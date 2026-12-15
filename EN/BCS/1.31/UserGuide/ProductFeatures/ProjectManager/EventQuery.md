# Event Query

BCS collects and persists the events of the clusters managed under a project so that they can be queried and analyzed later. You can filter events in several ways to quickly locate specific cluster events.

## Prerequisites

Before querying events, make sure that:

- You have logged in to BlueKing.
- The current user has been granted the **project view** permission of the project in BCS (bk_bcs_app) in BlueKing IAM.

## Query Conditions

You can filter events by the following conditions:

- **Cluster**: Select a specific cluster.
- **Namespace**: Select a namespace, or query across namespaces.
- **Date**: Use the date picker to filter events within a time range.
- **Search box**: The following conditions are supported:
  - **Component**: Filter events by component name.
  - **Resource type**: Select the resource type involved in the event.
  - **Event level**: Filter by severity, such as Normal or Warning.
  - **Resource name**: Enter a keyword of the resource name.

## Query Results

The results are displayed as a paginated list with the following key information:

- **Time**: When the event occurred.
- **Component**: The component that triggered the event.
- **Resource name**: The resource associated with the event.
- **Event level**: The severity of the event.
- **Event content**: The detailed description of the event.
