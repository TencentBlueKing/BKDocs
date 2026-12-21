# Collector Benchmark Results

## Collector Versions

Containerized version: `bk-log-collector` 0.3.x and later

Binary version: `bkunifylogbeat` 7.7.x and later

## Test Environment

- 64-bit OS: TencentOS Server 3.1 (TK4)
- CPU: 4 cores, Intel(R) Xeon(R) Platinum 8255C CPU @ 2.50GHz
- Memory: 4 GB
- Disk: Enhanced SSD cloud disk, peak I/O 140 MB/s

## Collection Performance

|   |   |   |   |   |   |
| - | - | - | - | - | - |
| **Log Type** | **CPU** | **Single-Line Log Size (KB)** | **Collection Throughput (MB/s)** | **Single-Core CPU Utilization (%)** | **Memory Usage (MB)** |
| File Line Log (Short) | Single Core | 0.1 | 110 MB/s | 100% | 33 MB |
| File Line Log (Long) | Single Core | 1 | 120.2 MB/s | 100% | 33 MB |
| File Multiline Log | Single Core | 0.84 | 11.5 MB/s | 100% | 186 MB |
| Container Stdout Log | Single Core | 0.1 | 71.7 MB/s | 100% | 33 MB |
