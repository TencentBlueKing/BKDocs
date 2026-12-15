# AI Assistant

The AI Assistant is built into Job. It helps check scripts and explain why a task failed. It is not a separate menu. The entry is embedded in the script editor and on the execution result page. If an administrator turns the capability off, the entry is hidden.

## Script check

The entry is in the upper-right corner of the script editor (manual script entry and script version editing):

![image-20261013195810](media/image-20261013195810.png)

- **Script check**: checks the current script against built-in script templates, points out syntax or logic issues, and suggests changes
- **AI more**: opens a general chat for questions about writing scripts or using Job

After the check, the assistant asks whether to rewrite the script from the suggestions. Built-in initialization snippets are not reported as problems.

## Failed-task analysis

On the step result page of a script execution or file transfer, when the task did not succeed, the log toolbar shows **Find out with AI**:

![image-20261013200410](media/image-20261013200410.png)

- Script task: uses the script, script parameters, and error log to explain the main cause and suggest what to do
- File-transfer task: uses the pre-analysis (failure source, hosts that failed to upload or download) to summarize the cause and suggest what to do

Successful tasks do not show the entry.

If the log is too long to parse, select part of the log before starting the analysis.

## Notes

- The AI Assistant depends on the model service configured for the platform. The entry does not appear when that service is not enabled
- Its suggestions do not replace high-risk statement detection. High-risk rules still apply as scan or block
- Problems that involve the GSE Agent, the network, or the underlying control platform still need to be investigated there
