# Your First Flow

> Flow orchestration is the core capability of Standard OPS. By visually dragging and connecting modular plugins on the canvas, you can automate cross-system operational workflows for a wide range of scenarios.

## Standard OPS Flow

A flow models real-world operational steps and connects them using flexible control logic (parallel, exclusive branching, and conditional-parallel gateways).

## Standard OPS Plugin

A plugin is the smallest execution unit in Standard OPS, encapsulating backend system APIs with structured input forms and validation rules—such as running a script on JOB, creating a cluster in CMDB, or sending a notification.

In addition to built-in BlueKing plugins, you can also integrate third-party plugins for internal enterprise services or cloud platforms.

## Hands-On Walkthrough

Below is a minimal workflow example: execute a shell script on target hosts and then send a notification.

### 1. Create a Flow

Under a demo project, navigate to **Flows** and click **New**:

![Create a flow](./images/1.png)

### 2. Orchestrate the Flow

Add a JOB script execution node followed by a message notification node.

Double-click the first node to open its configuration panel and select **Job Platform (JOB) - Fast Execute Script**:

![Select JOB Fast Execute Script plugin](./images/2.png)

Configure the script node parameters:

![Configure script parameters](./images/3.png)

![Configure target servers](./images/4.png)

Add a message notification node (see [Quick Operations on Standard OPS Canvas](https://bk.tencent.com/s-mart/community/question/10032) for canvas shortcuts):

![Add notification node](./images/5.png)

![Select notification plugin](./images/6.png)

Configure the notification node parameters:

![Configure notification parameters](./images/7.png)

### 3. Create a Task

A flow is a reusable template. Once saved, click **New Task** to instantiate and run it:

![New task from flow](./images/8.png)

![Fill task parameters](./images/9.png)

### 4. Execute and Monitor the Task

![Execute task](./images/10.png)

Click any node to inspect its execution details—for JOB script nodes, you can jump directly to JOB to view full execution logs:

![Inspect node execution details](./images/11.png)

Inspect a failed node:

![View failed node](./images/12.png)

After resolving the underlying issue, hover over the failed node to click **Retry** or **Skip**:

![Retry or skip failed node](./images/13.png)

Edit task global parameters:

![Open task parameters](./images/14.png)

![Edit task parameters](./images/15.png)

View additional task information:

![More task information](./images/16.png)

The walkthrough above demonstrates a straightforward sequential flow without complex branching. For more advanced orchestration patterns, see the Standard OPS section of the [7.0 Product Feature Usage Series](https://bk.tencent.com/s-mart/community/question/9761?type=answer).
