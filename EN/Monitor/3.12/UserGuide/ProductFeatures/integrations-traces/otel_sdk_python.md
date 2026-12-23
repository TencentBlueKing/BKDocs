# Instrument a Python service with OpenTelemetry

This example starts a local HTTP service that handles one request. It records a server span named `GET /demo` and a child span named `inventory.check`. It sends both spans to the same APM application over OTLP/HTTP or OTLP/gRPC.

## Prepare the application and dependencies

[Create or select an APM application](../scene-apm/apm_monitor_overview.md) in the target business and enable trace reporting. Open **New Service** and locate the application token and reporting endpoint for your protocol. Select **Quick Start**, enter the service name, and select Python.

In an isolated Python environment, run one of the following commands for your protocol. The example uses manual instrumentation. For an existing framework, see the [Python instrumentation packages](https://github.com/open-telemetry/opentelemetry-python-contrib/tree/main/instrumentation).

**OTLP/HTTP**

```bash
python3 -m pip install opentelemetry-api opentelemetry-sdk opentelemetry-exporter-otlp-proto-http
```

**OTLP/gRPC**

```bash
python3 -m pip install opentelemetry-api opentelemetry-sdk opentelemetry-exporter-otlp-proto-grpc
```

## Configure the example

Set the following environment variables for the process. Inject `TOKEN` through your credential manager. Keep it out of source code, command history, and logs.

| Variable | Value |
| --- | --- |
| `SERVICE_NAME` | The service name entered during setup. This sets `service.name`. |
| `TOKEN` | The reporting token for this APM application. This sets `bk.data.token`. |
| `EXPORTER` | The installed exporter, either `http` or `grpc`. |
| `OTLP_ENDPOINT` | The reporting URL for the selected protocol. Include the `https://` or `http://` prefix. For HTTP, use the base URL or the full URL ending in `/v1/traces`. For gRPC, use the service URL without a path. |

Save the following code as `demo.py`. The program calls `http_instrument()` or `grpc_instrument()` according to `EXPORTER`, registers the exporter, then gets the tracer. Run it as a separate process to avoid initializing a second tracer provider in an existing service.

```python
import os
from urllib.parse import urlsplit
from wsgiref.simple_server import make_server

from opentelemetry import trace
from opentelemetry.sdk.resources import Resource
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor


def required(name):
    value = os.getenv(name, "").strip()
    if not value:
        raise SystemExit(f"Set {name} before starting the example")
    return value


def http_instrument(endpoint):
    from opentelemetry.exporter.otlp.proto.http.trace_exporter import OTLPSpanExporter

    if not endpoint.endswith("/v1/traces"):
        endpoint += "/v1/traces"
    return OTLPSpanExporter(endpoint=endpoint)


def grpc_instrument(endpoint):
    from opentelemetry.exporter.otlp.proto.grpc.trace_exporter import OTLPSpanExporter

    if urlsplit(endpoint).path:
        raise SystemExit("Use the gRPC endpoint without a path")
    return OTLPSpanExporter(endpoint=endpoint, insecure=endpoint.startswith("http://"))


def main():
    service = required("SERVICE_NAME")
    token = required("TOKEN")
    protocol = required("EXPORTER")
    endpoint = required("OTLP_ENDPOINT").rstrip("/")
    url = urlsplit(endpoint)
    if (
        url.scheme not in ("http", "https")
        or not url.hostname
        or url.username is not None
        or url.query
        or url.fragment
    ):
        raise SystemExit("Use an HTTP or HTTPS URL without credentials, query or fragment")

    if protocol == "http":
        exporter = http_instrument(endpoint)
    elif protocol == "grpc":
        exporter = grpc_instrument(endpoint)
    else:
        raise SystemExit("Set EXPORTER to http or grpc")

    resource = Resource.create({"service.name": service, "bk.data.token": token})
    provider = TracerProvider(resource=resource)
    provider.add_span_processor(BatchSpanProcessor(exporter))
    trace.set_tracer_provider(provider)
    tracer = trace.get_tracer("checkout-demo")

    def handle_request(environ, start_response):
        with tracer.start_as_current_span("GET /demo", kind=trace.SpanKind.SERVER) as root:
            with tracer.start_as_current_span("inventory.check"):
                body = b"OK\n"
            print(f"Trace ID: {root.get_span_context().trace_id:032x}")
            start_response("200 OK", [("Content-Type", "text/plain")])
            return [body]

    try:
        with make_server("localhost", 8000, handle_request) as server:
            print("Ready for one request at http://localhost:8000/demo")
            server.handle_request()
        if not provider.force_flush(timeout_millis=10000):
            raise SystemExit("Timed out while flushing spans")
    finally:
        provider.shutdown()


if __name__ == "__main__":
    main()
```

## Send and verify a request

1. Run `python3 demo.py` in the terminal where you set the variables. Wait for the `Ready` message.
2. In a second terminal, run `curl http://localhost:8000/demo`. The service returns `OK`. The first terminal prints the trace ID and waits for the batch to flush before exiting. Check for export errors there.
3. Open [Explore → Traces](../data-visualization/explore_traces.md). Select the target business, application, and a time range that covers the request. Search for the printed trace ID, verify the service name, and check that `inventory.check` appears under `GET /demo`.
4. An `OK` response confirms only that the local service handled the request. If the trace is missing in APM, [check delivery and sampling](./otel_sdk_faq.md). Restart the example before sending another test request.
