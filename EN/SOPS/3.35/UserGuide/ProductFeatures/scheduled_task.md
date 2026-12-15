# Scheduled Tasks

One-time scheduled tasks execute a flow template automatically at a specific future timestamp.

![Scheduled Tasks](../assets/image-20220915155953536.png)

## 1. Create a Scheduled Task

A scheduled task requires three core settings:

- **Target Flow and Execution Scheme**: Select the flow template and optional execution scheme.
- **Start Time and Timezone**: Choose the execution timestamp and timezone via the timezone picker. Standard OPS validates that the scheduled time is in the future under the selected timezone and displays list times in the user's timezone.
- **Input Parameters**: Fill in the flow's global input variables and view the dynamically loaded notification channels.

![Scheduled Task Timezone Selector](image/scheduled_task/scheduled-task-timezone.png)

![Create Scheduled Task](../assets/image-20220915160115798.png)

## 2. Edit a Scheduled Task

You can edit a scheduled task to update its start time, timezone, execution scheme, or input parameters.

> Note: A scheduled task can only be edited while its status is **Not Executed**.

## 3. Flow Version Behavior

When the scheduled start time arrives, Standard OPS always instantiates the task using the latest version of the linked flow template—no manual snapshot sync is required.

![1689057591313](image/scheduled_task/1689057591313.png)
