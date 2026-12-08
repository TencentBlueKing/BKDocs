# CLI Quick Start

## Introduction

`bkms-cli` is the command-line tool for BlueKing Service Governance Platform. It can view basic application information, build, deploy, and query deployment results.

## Install

Before you install, check [GitHub Releases](https://github.com/TencentBlueKing/blueking-service-governance/releases) for the version you want. Pin a version in production and in pipelines. Do not use `latest`.

Install with npm (Node.js 18 or later):

```shell
npm i -g @blueking/bkms-cli@<version>
```

Or install with Go (Go 1.25.5 or later):

```shell
go install github.com/TencentBlueKing/blueking-service-governance/bkms-cli@<version>
```

To upgrade, replace `<version>` with the target version, and read that version's changelog before you upgrade.

## Log In

The tool needs to authenticate you. If you are not authenticated, or the credentials have expired, log in again to refresh them.

### Interactive Login

`bkms-cli` can log in interactively. Run `bkms-cli login`:

```shell
$ bkms-cli login
Now we will open your browser...
Please copy and paste the access_token from your browser.
>>> AccessToken: ********  # Copy the AccessToken from the browser window that opened, and paste it here
User login... success!
```

### Login Without a Browser

When you run `bkms-cli login` on a remote server or another environment that cannot open a local browser, the terminal says the browser could not be opened automatically.

Open `https://bkms.example.com/user_token/token?redirect_login=true` in a local browser (replace `bkms.example.com` with the real platform domain), copy the `access_token` shown on the page, then run `bkms-cli login --access-token <token>` in the terminal.

## Credential Safety

- Log in only on a trusted terminal. Do not pass a token in chat, a ticket, a screenshot, or a command log.
- When you use `--access-token`, avoid leaving the command in shell history or the process list. Clear those records after login.
- CLI configuration is stored in the current user's home directory. Do not share that directory, and make sure the configuration file is readable and writable only by the current user.
- Automation should use a dedicated account and its own credentials. Do not reuse a personal token.
