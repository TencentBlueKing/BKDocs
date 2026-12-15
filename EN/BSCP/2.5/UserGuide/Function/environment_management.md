# Environment Management

An environment belongs to a project. One project can keep separate configuration for development, testing, staging, and production. A service is created in the environment currently selected in the console. Clients set `env_name` to choose which environment to pull.

Each project has one protected default environment. Its name is `Default` and its type is production (`prod`). When a client omits `env_name`, the server uses this default environment.

## Environment types

Choose one type when creating an environment:

* `dev`: development
* `test`: testing
* `staging`: staging
* `prod`: production

The environment name is the `env_name` used by clients. The name is unique within the project.

## Create an environment

Select the project at the top of the page and open Environment Management. The page shows the current project. Click "新增环境" and fill in the name, type, and description.

## View and maintain

Search environments by name, description, or creator. An environment can be edited or deleted. The default environment `Default` is protected and cannot be deleted. Deleting an environment cannot be undone.

Files already delivered to clients stay on those machines. After deletion, clients can no longer pull a new release by that environment name.
