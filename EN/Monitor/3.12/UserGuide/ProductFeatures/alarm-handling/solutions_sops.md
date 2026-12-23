# Run a Standard Operations workflow from an alert

A Standard Operations (SOPS) workflow can coordinate a sequence of actions. This example sends a notification and checks disk usage on the affected host.

## Check permissions

Check the workflow execution permissions for the target project. The example uses these defaults.

Role | Default execution permission
---|---
Operations | Granted
Developer | Not granted
Product manager | Not granted

Ask an authorized operator to prepare the workflow if necessary. Confirm that the execution identity can run the workflow on the selected hosts.

## Create the workflow

### Define a global variable

Add a global variable for the target host address. The workflow will receive the variable from the alert handling action.

<!-- FIGURE-PENDING EN-0210 -->

Use an input field for the IP address variable.

### Step 1. Notify the responsible team

Add a notification node and configure the message and recipients.

<!-- FIGURE-PENDING EN-0211 -->

Select recipients individually or use a group from the CMDB business.

### Step 2. Check disk usage

Add a JOB script execution node after the notification. Set the business, script source, and target using the host variable. The example runs `df -Th` to display filesystem types and disk usage. This command only reports usage. Review the failure handling settings and connect the node to the end of the workflow.

<!-- FIGURE-PENDING EN-0212 -->

## Configure and test the alert handling action

Create an action of type Standard Operations and select the project and workflow.

<!-- FIGURE-PENDING EN-0213 -->

Map the global variables to values from the alert. Confirm the target address and recipients.

<!-- FIGURE-PENDING EN-0214 -->

Test the action using an authorized test target.

<!-- FIGURE-PENDING EN-0215 -->

Follow the workflow progress and check the order of the nodes.

<!-- FIGURE-PENDING EN-0216 -->

When the test finishes, review the result of each step.

<!-- FIGURE-PENDING EN-0217 -->

Open the task details in Standard Operations to verify the inputs and output.

<!-- FIGURE-PENDING EN-0218 -->

## Attach the action to an alert rule

Open the alert rule, select the trigger condition for handling, and choose the saved workflow action. Review the configuration before saving.

<!-- FIGURE-PENDING EN-0219 -->
