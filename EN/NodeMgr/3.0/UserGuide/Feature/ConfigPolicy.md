# Configuration Policy

Configuration policies customize node configurations by combining conditions and orchestrating their delivery — a general configuration capability maintained by administrators. There are three types: Agent configuration policies, Proxy configuration policies, and plugin configuration policies.

## Manage Configuration Policies

Go to "Policy Management" and select Agent, Proxy, or plugin configuration policies. Click "New Configuration Policy" to add a policy, or view, enable, disable, or delete existing policies in the list. Click "Sort and Preview" to adjust the policy order and preview the policies and configuration matched for a specified target.

![Configuration policy list](assets/feat-config-policy-list.png)

## Agent Configuration Policy

Agent configuration policies are used to set the configuration of Agent nodes. For example, enabling `logger_path` and filling in a path specifies the output directory for the Agent process's log files.

![Agent configuration policy](assets/feat-config-policy-agent.png)

## Proxy Configuration Policy

Proxy configuration policies describe the configuration of Proxy nodes. For example, `all_logger_path` overrides the log storage directories of the Agent, file, and data processes on a Proxy node at once, and `all_logger_level` overrides log levels.

## Plugin Configuration Policy

Plugin configuration policies describe the configuration and installation rules of plugin nodes, and are used to deliver and manage plugin process configurations in a unified way.

### Applying Agent and Proxy Configuration Policies

After saving a configuration policy, if you need to apply the change to existing nodes, go to the corresponding Agent or Proxy status page, select the target nodes, and click "Restart". The restart dialog has "Reload Configuration" checked by default, which re-renders the configuration and restarts the node service; uncheck it if you don't need to reload the configuration. The execution result can be viewed in "Node Manager → History".

Change records for configuration policies can be viewed in "Policy Management → Operation Records".
