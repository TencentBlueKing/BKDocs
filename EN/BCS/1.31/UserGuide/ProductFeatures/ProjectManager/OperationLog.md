# Operation Records

Operation records track the operations that users perform in a project and their results, which makes it easier to trace and analyze problems.

## Prerequisites

Before querying operation records, make sure that:

- You have logged in to BlueKing.
- The current user has been granted the **project view** permission of the project in BCS (bk_bcs_app) in BlueKing IAM.

## Query Conditions

You can query operation records by the following conditions:

- **Operation object type**: The type of object to query, including:
  - All
  - Project
  - Cluster
  - Node
  - Node pool
  - Cloud account
  - Namespace
  - Template set
  - Variable
  - Kubernetes resource
  - Helm
  - Cluster component
  - Chart
  - WebConsole
  - Log collection rule
- **Operation type**:
  - All
  - Create
  - Update
  - Delete
  - Start
  - Stop
- **Status**:
  - All
  - Success
  - Failed
  - Pending
  - Unknown
- **Date**: Query within a specified time range.

## Query Results

The results are displayed as a paginated list with the following fields:

- **Time**: When the operation occurred.
- **Operation type**: The type of operation performed.
- **Object type**: The level or type of the operated object.
- **Status**: The result of the operation.
- **Operator**: The user who performed the operation.
- **Description**: The detailed description of the operation.

> Note: The steps and logs of cluster tasks, such as cluster creation and adding or removing nodes, are available in the **operation records** of the cluster, where failed tasks can be retried or skipped. See [Cluster Information and Tasks](../ClusterManager/ClusterOps.md).
