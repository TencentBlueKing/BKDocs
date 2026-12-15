# What is the synchronization logic of the job template and the execution plan?

If you understand the BlueKing operating platform, you know that a job execution plan is an executable instance derived from a job template;

So what content in the modified job template will cause the execution plan to be out of sync with it? And which places to modify the template will not affect the execution plan?

This chapter will explain in detail the three main points of the template and execution plan synchronization logic in the job platform:

### 1. Modifying the basic information of the template will not cause the execution plan to be out of sync

![image-20201015171458835](media/image-20201015171458835.png)

### 2. Modifying the initial value and description of global variables in the template will not cause the execution plan to be out of sync

![image-20201015171608662](media/image-20201015171608662.png)

### 3. In addition, modifying any other content will cause the execution plan to be out of sync

The core includes the following key elements:

- Adjust the order of steps
- Add/subtract job steps
- Modify any field value within the step
- Increment/decrement global variables
- Modify variable related field values other than default value and description

If a plan variable follows the job default, the plan uses the latest job default when that default changes, and this alone does not mark the plan as pending sync. A variable marked **Not following the homework** keeps the plan value. See [What does “Not following the homework” mean for a plan variable?](what-is-follow-template.md).