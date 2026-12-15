# Frequently Asked Questions

## 1. Can Standard OPS integrate with internal enterprise IT systems?

Yes. You can integrate external services through BlueKing third-party plugins directly in flow orchestration, or build custom built-in plugins by following [Standard Plugin Development](../Appendix/Django.md).

## 2. Why does starting a task fail with `node(...) does not exist, may not have been executed` while the task status shows `Unknown`?

The Standard OPS execution engine relies on RabbitMQ and the Celery workers in the `pipeline` module. Verify that RabbitMQ and all Celery worker processes are healthy, and inspect worker logs for consumption errors.

## 3. Why does a task start, but a plugin node fails with `TypeError: int() argument must be a string or a number, not 'NoneType'`?

Standard OPS relies on Redis to cache task execution states and plugin input/output data. Refer to the [Deployment and Initialization Guide](../../Operation/InstallationGuide/Environment.md) to verify Redis addon connectivity and environment variables before redeploying.
