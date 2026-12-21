# Custom Reporting

You can ingest logs into BlueKing Log Platform (BKLog) via Custom Reporting. Custom-reported data can be sent through a collector or using a specified protocol such as OTLP. Custom Reporting has specific usage requirements that must be followed during integration.

Custom Reporting supports two data types: Container Log Reporting and OTLP Log Reporting (API rate limit: 50,000 req/s). For detailed reporting requirements, refer to the help documentation on the right side of the page.

![BKLog Custom Reporting (English)](media/en_24_manage_custom_report.png)

 

**Integration Workflow:**

- Basic Information: Configure the Display Name, Data Type, Data Name, Data Category, and Description;
- Storage Settings:

    - Storage Cluster: Choose the Shared Cluster, or select a Dedicated ES Cluster if your business has one;
    - Data Pipeline: Select an existing data pipeline for log reporting;
    - Specify the Retention Period, Replicas, and Shards to complete the configuration.
    

![BKLog Custom Reporting (English)](media/en_24_manage_custom_report.png)
