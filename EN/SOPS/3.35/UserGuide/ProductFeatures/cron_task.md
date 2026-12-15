# Periodic Tasks

Periodic tasks execute a flow template automatically on a recurring schedule.

The list pins favorited and **enabled periodic tasks at the top**, displays timestamps according to the user/task timezone, and lets you filter periodic tasks whose **source flow template has updates**. Stale periodic tasks that have not been updated for a long time trigger automated email reminders.

![Periodic Tasks](../assets/image-20220915155737486.png)

## 1. Create a Periodic Task

A periodic task consists of three core parts:

- **Target Flow**: A project flow or an accessible common flow.
- **Cron Expression and Timezone**: Standard Crontab syntax paired with a timezone selector defining the schedule timezone.
- **Input Parameters**: Global variable values supplied on each scheduled trigger.

> Note: The executor of a periodic task is always the **last updater** of the periodic schedule. Editing or toggling a periodic task updates its executor and writes an audit event.

![Periodic Task Timezone Selector](image/cron_task/cron-task-timezone.png)

![1689048688364](image/cron_task/1689048688364.png)

## 2. Update a Periodic Task

- Creating a periodic task saves a snapshot of the flow template. When the source flow changes, the list displays a top warning banner and an inline update arrow next to affected templates (click **View Now** or filter by flow updates to inspect them), without automatically overwriting the snapshot.
- Click **Edit** to sync the periodic task to the latest flow version (automatically including newly added nodes) and adjust its cron expression, timezone, or input parameters.

![Periodic Task Template Update Notice](image/cron_task/cron-task-template-update.png)

![1689049178132](image/cron_task/1689049178132.png)
