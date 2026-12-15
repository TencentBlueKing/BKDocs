# Job execution plan

The execution plan page gathers the execution plan collections of all job templates, providing users with quick operations when managing or changing execution scenarios.

![image-20241029172511712](media/image-20241029172511712.png)

### Create a new execution plan

Click the "**New**" button above the table to create a new execution plan. Since the entry is not from the "job template", the user needs to choose which job to create the execution plan for (as shown below)

![image-20241029172606265](media/image-20241029172606265.png)

### Batch sync

The "Batch Synchronization" function supports parallel operations across job templates, providing a more convenient operation path

![image-20241029172952416](media/image-20241029172952416.png)

![image-20241029173028239](media/image-20241029173028239.png)

### Batch edit variable values

This function is useful when the same variable (same name + same type) of multiple execution plans needs to modify the variable value uniformly!

![image-20241029182756650](media/image-20241029182756650.png)

Select the variable you want to modify and fill in the latest value:

![image-20241029182906342](media/image-20241029182906342.png)

Clicking "Next" will display the data comparison between the original value and the updated value, as well as the associated execution plan using the variable, to help users confirm the accuracy of the change again, and click "Submit" to complete the update.

Variables that follow the job default do not appear in the batch-edit list. Switch them to **Not following the homework** on the plan, or edit the default value on the job. See [What does “Not following the homework” mean for a plan variable?](../FAQs/what-is-follow-template.md).

![image-20241029182940601](media/image-20241029182940601.png)