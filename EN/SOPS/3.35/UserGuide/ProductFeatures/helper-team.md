# Helper Team

The Helper Team (Function Center) enables flow owners to delegate routine task execution via **Execution Proxies** to dedicated operators or external support teams, freeing engineering and core operations teams from repetitive execution work.

- **Permission Requirements (IAM V4)**: Users need **Function Center** (`function_view`) permission to enter the page, or can be granted the built-in **Business Function Executor (`biz_function_executor`)** role to view, claim, and operate delegated tasks for designated projects.
- **Filtering and API Enhancements**: Filter tasks by creator, claimant, execution status (e.g., not executed, running), and project; open APIs also support filtering Helper Team tasks and claiming them programmatically.

![Helper Team](../assets/image-20220915161532331.png)

## Create a Helper Team Task

1. **Submit from a Project**: When creating a task, set the task type to **Helper Team**. After submitting parameters, the task enters the Helper Team queue in **Pending Claim** status (API task creation also returns a direct claim URL via `function_task_claim_url`).

![1689066812979](image/helper-team/1689066812979.png)

![1689066902474](image/helper-team/1689066902474.png)

2. **Create Directly in Helper Team**: Operators holding **View Flow** (`flow_view`) and **New Task** (`flow_create_task`) permissions can also initiate tasks directly from the Helper Team page.

![Create Task in Helper Team](../assets/image-20220915161825946.png)
