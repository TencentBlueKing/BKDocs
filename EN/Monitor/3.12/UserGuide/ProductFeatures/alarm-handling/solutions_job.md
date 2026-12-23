# Run a JOB task from an alert

Configure a reusable action to run a JOB execution plan when an alert rule triggers. This example checks disk usage on the affected host.

## Check permissions

Check both job orchestration and execution permissions in JOB. The example assumes the following role defaults.

Role | Default JOB permissions
---|---
Operations | Orchestrate and execute jobs
Developer | Neither permission granted by default
Product manager | Neither permission granted by default

If you cannot create the job, ask an authorized operator to prepare it. Verify that the execution identity has permission to run the plan on the target hosts.

## Prepare a job

Create or open the job in JOB and define the step that checks disk usage.

Add a global variable of type **Host list**, for example `ip_list`. Mark it as required so that the job receives a target list.

<!-- FIGURE-PENDING EN-0200 -->

Use the host list variable as the target for the job step.

<!-- FIGURE-PENDING EN-0201 -->

Save the execution plan under a name you can identify in the alert configuration.

<!-- FIGURE-PENDING EN-0202 -->

## Configure and test the action

Create an alert handling action. Select JOB as its type, choose the business and execution plan, and give the action a descriptive name.

<!-- FIGURE-PENDING EN-0203 -->

Map the job’s host list variable to the target from the alert. Check the other global variables before testing.
<!-- FIGURE-PENDING EN-0204 -->

Start a test with a host you are authorized to use.

<!-- FIGURE-PENDING EN-0205 -->

Follow the processing steps and check the resolved targets.

<!-- FIGURE-PENDING EN-0206 -->

Review the final status. If the run failed, check the inputs and execution permissions before trying again.

<!-- FIGURE-PENDING EN-0207 -->

Open the job details to verify the command output for the expected host.

<!-- FIGURE-PENDING EN-0208 -->

## Attach the action to an alert rule

In the rule’s alert handling section, choose when the action should run. Select the saved JOB action and preview the configuration. Review the safeguards for repeated executions before saving the rule.

<!-- FIGURE-PENDING EN-0209 -->
