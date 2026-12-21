# Wildcard Guide

When configuring host or container log collection paths, BlueKing Log Platform (BKLog) supports standard wildcards to batch-match multiple directories or log files. This guide summarizes supported wildcard syntax and common log path configuration examples.

## I. Wildcard Syntax Quick Reference

| Symbol | Meaning | Matching Example |
| --- | --- | --- |
| `*` | Matches any sequence of characters of any length (including 0 characters), without crossing directory boundaries | `/var/log/nginx/*.log` matches `/var/log/nginx/access.log` and `/var/log/nginx/error.log` |
| `?` | Matches any single character | `/data/logs/app_?.log` matches `app_1.log` and `app_a.log`, but not `app_10.log` |
| `[list]` | Matches any **single** character listed in `list` | `/data/logs/node[123].log` matches `node1.log`, `node2.log`, and `node3.log` |
| `[!list]` | Matches any single character **not** in `list` | `/data/logs/app_[!0].log` matches `app_1.log`, but not `app_0.log` |
| `[c1-c2]` | Matches any single character in the range from `c1` to `c2` (e.g., `[0-9]`, `[a-z]`) | `/data/logs/worker_[0-9].log` matches `worker_0.log` through `worker_9.log` |
| `{string1,string2,...}` | Matches any one complete substring inside the braces (separated by commas with no spaces) | `/var/log/nginx/{access,error}_*.log` matches both `access_*.log` and `error_*.log` |

## II. Common Log Path Examples

| Scenario | Recommended Path Pattern | Notes |
| --- | --- | --- |
| Collect all `.log` files in a directory | `/data/logs/order/*.log` | Matches only top-level files in the directory; specify an explicit extension to avoid collecting temporary files or archives |
| Date-rotated log files | `/data/logs/app/server_202*.log` or `/data/logs/app/server_*.log` | Automatically discovers new files created by daily or hourly log rotation |
| Collect logs across multiple microservice subdirectories | `/data/logs/service-*/app.log` | `*` can be used in intermediate directory names to match all subdirectories starting with `service-` |
| Collect two logs with fixed prefixes simultaneously | `/data/logs/nginx/{access,error}.log` | Covers multiple explicitly named log files in a single path rule |
| Multi-process logs distinguished by numeric IDs | `/data/logs/worker_[0-9]?.log` | Matches two-digit numbered worker logs (e.g., `worker_01.log` through `worker_99.log`) |

## III. Usage Precautions

1. **Always use absolute paths**: Linux paths must start with `/` (e.g., `/data/logs/app/*.log`), and Windows paths must include the drive letter (e.g., `D:\logs\app\*.log`).
2. **Avoid matching compressed archives and binary files**: Avoid broad patterns like `/data/logs/*`; specify file extensions (such as `*.log` or `*.txt`), or exclude archives via regex in the **Path Blacklist** setting (for example, `.*\.(gz|zip|tar)$` to exclude `.gz`, `.tar`, and `.zip` files).
3. **Control the number of matched files per host**: Matching too many historical cold files increases file handle usage and scan overhead on the collector. Pair wildcards with periodic log cleanup policies or match more precisely by date.
4. **Configure distinct directory layouts as separate paths**: If log directories differ significantly in structure, click `+` next to **Log Path** in Collection Configuration to add separate path entries for better readability and easier troubleshooting.
