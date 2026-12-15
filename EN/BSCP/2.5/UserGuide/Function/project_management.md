# Project Management

This page matches community release v2.5.20-ce.

A business is still the boundary for resource isolation and permissions. Starting with 2.5, a business contains projects, so services in the same business can be separated by delivery unit. Services, groups, templates, variables, and clients all live under business / project / environment.

Each business has one protected default project named "默认项目". When a client omits `project_key`, the server uses this default project. A business that keeps a single set of configuration can stay on the default project.

## Project key

Each project has a project key that starts with `BK-BSCP-`. Clients set `project_key` to choose which project's configuration to pull. The key can be copied from the project list.

## Create a project

Open Project Management in a business and click "新增项目". Fill in the project name and description.

Creating a project also creates its default environment. The environment name is `Default`, the type is production (`prod`), and the environment is protected.

## View and maintain

The project list shows the name, project ID, description, environment count, service count, creator, and creation time. You can search by project name, description, or creator.

A project can be edited or deleted. The default project is protected and cannot be deleted. Deleting a project cannot be undone. Confirm that its environments and services are no longer in use before deleting it.
