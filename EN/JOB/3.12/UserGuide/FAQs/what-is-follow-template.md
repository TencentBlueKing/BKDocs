# What does “Not following the homework” mean for a plan variable?

Starting with 3.12, each global variable on a job plan has an info icon. The screenshot shows **Not following the homework**:

> That is, the default values will not change along with the new version of the job; they should be manually modified as needed.

The on-screen word is `homework`. It means the job.

## Not following the homework

- The plan keeps its own value
- Changing the job default does not overwrite that plan value
- Changing only the job default or description does not mark the plan out of sync

Use this when the same job needs different targets or accounts in different plans.

## Following the job default

When the variable is not in that mode, the plan value stays with the job default:

- The plan value is locked and cannot be edited on the plan
- When the job changes the default value, the plan uses the latest value
- Batch edit skips these variables

Use this when every plan should keep the same default as the job, for example a shared timeout message or a shared account.

## Relation to sync status

This switch controls whether the plan value tracks the job default. It is separate from whether the plan is pending sync.

Adding or removing variables, or changing the name, type, or required flag, still marks the plan pending sync. During sync:

- Variables that follow the job default are rebuilt from the job
- Variables that are not following the homework keep the plan value when possible

See [What is the synchronization logic of the job template and the execution plan?](what-changes-will-cause-plan-outofsync-with-template.md).
