# Log Ingestion Overview

BlueKing Log Platform (BKLog) supports multiple log ingestion methods, each tailored to specific scenarios and feature sets. Overall, there are four major categories of ingestion methods.

## Category 1: Collection & Reporting from Source Logs

Collecting and reporting logs directly from their source provides the most complete set of log capabilities and unlocks all platform features.

* Environments: Physical/VM environments, container environments
* Log formats: Line Log, Multiline Log, Windows Event, K8s Event
* Ingestion methods: Collector-based collection, Push reporting
* Log processing: Log Parsing, Log Clustering
* Storage management: Log index management, hot/cold data tiering
* Log consumption: Log Search (Explore), Log Archiving, Log Extraction, Log Alerting, Log Visualization

## Category 2: Ingestion from Existing ES Storage

If logs have already been collected into Elasticsearch (ES) storage by other tools, you can connect the ES storage source directly to use them in BKLog.

* Log consumption: Log Search (Explore), Log Visualization, Log Alerting

## Category 3: Ingestion from BKBase

BKBase also provides log ingestion capabilities that cover most standard log collection needs and uses the same log collector as BKLog.

Compared with BKLog, BKBase offers advanced log parsing capabilities, and parsing configurations can be switched between BKLog and BKBase.

However, BKBase covers fewer ingestion scenarios—for example, it lacks container logs, Windows Events, and push reporting.

## Category 4: Custom Reporting

Logs can be reported via Kubernetes YAML configuration files or via OpenTelemetry (OTel) SDKs.
