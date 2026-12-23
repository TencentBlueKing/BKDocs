# Create a service workflow for alert handling

Use ITSM to route an alert through a service workflow when several teams need to coordinate their response.

## Prepare the project and service

Choose the ITSM project that owns the response process. Define the information that operators need when they receive a ticket.

### Create a service

In ITSM, open the project’s services and create a service.

<!-- FIGURE-PENDING EN-0196 -->

Give the service a name and choose its directory and type.

- Group services in a directory that reflects the business, such as infrastructure or shared services.
- Choose incident management or problem management according to the response process.

### Design the ticket form

Start from a form template, copy the form from an existing service, or create a custom form. Check which fields the alert handling action must supply.

<!-- FIGURE-PENDING EN-0197 -->

### Design the workflow

Arrange the workflow steps in the order the team handles incidents. For each step, identify the responsible role and the condition for continuing.

Review the sequence from ticket creation to completion before using the service in an alert handling action.

<!-- FIGURE-PENDING EN-0198 -->
<!-- FIGURE-PENDING EN-0199 -->
