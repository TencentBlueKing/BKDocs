# Notification

The message notification setting function helps users to grasp the execution status of tasks in a more timely manner, and supports selecting different notification methods for specific objects according to different task types.

![image-20241029180228360](media/image-20241029180228360.png)

- There are three operation channels: `page execution`, `API call`, `scheduled task`
- Configuration of notifications is saved per individual dimension
- The notification object can choose the built-in role of the operation platform (such as `task executor`) and the role of the business itself (such as `business operation and maintenance` `developer`)
- The selection of people to be notified is restricted by the communication blacklist in `Global Settings`
- The channel of the notification method comes from the setting of `Global Settings`
- The platform can limit how many messages a business sends. After the daily quota is used up, that notification fails and reports insufficient quota
- A scheduled task can skip this page and use task-level notification instead. See [Crons](Crons.md)