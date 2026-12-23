# Explore profiling data

A profile shows where a program spends CPU time or allocates memory. Choose **Application Services** to inspect data reported by a running service. If you already have a profile, open **File Analysis** directly.

## Query an application service

1. Enable profiling when you [create or configure an APM application](../scene-apm/apm_monitor_overview.md). Follow the [SDK integration instructions](../integrations-profiles/profiling_usage.md) and verify that the service handled requests and sent profiles during the period you want to inspect.
2. Open **Explore → Profiling → Application Services**. Check the business, application, service and time range. Use **Add Condition** to filter by available labels.
3. Select a data type and aggregation method. For a service that reports allocations, use `ALLOC_OBJECTS` to count allocated objects and `ALLOC_SPACE` to measure allocated bytes. Allocation volume alone does not tell you how much memory is still in use.
4. Locate the period of interest in **Total trend**. Sort the function list by cost and follow wide paths in the flame graph. When available, choose `CPU` for processor time or `INUSE_SPACE` for memory held by live objects.

![Allocation count over time for an application service](../../assets/monitor-312/profileservice.png)

If the application or service is missing, check its integration settings and refresh the list. If the service is listed but a search returns nothing, check the time range, remove extra filters and confirm the profile type being reported.

## Analyze a file

Open **File Analysis** and select **Upload File**. The form accepts `pprof` and `perf_script` files. You can upload multiple files, up to 50 MB each. For a perf recording, follow the [perf instructions](../integrations-profiles/perf.md) to generate the required format.

![Upload multiple pprof or perf_script files up to 50 MB each](../../assets/monitor-312/profilefile.png)

Once parsing finishes, select a file and inspect the function list and flame graph. If uploading or parsing fails, check the format, file size and error message. Check that the profile may be shared with the selected business before uploading it.

## Follow a profile to a trace

If the profile includes a matching `span_id`, use **Trace data** to inspect the distribution for the interval and open [the span](./explore_traces.md). You can also open the associated profile from the span details. If no records match, verify the service, time range and identifiers sent by the SDK.

## Compare profiles

To investigate a performance change after a release, compare two label sets or time ranges where comparison is available. Keep the service, profile type and aggregation method consistent. Check call counts, function costs and hot paths. A change in traffic volume can also affect the totals.
