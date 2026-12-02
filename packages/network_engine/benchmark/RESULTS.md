# Release performance investigation

Measurements used Flutter 3.47.2 and Dart 3.13.2. The desktop host was an
Apple M4 Pro. Clients warmed their own connections against the same endpoint,
then ran six alternating rounds. The desktop cleartext runs used 200 buffered
1 KiB requests and 32 streamed 16 MiB requests per client per round.
The HTTPS run used 80 buffered requests and 16 streamed 16 MiB requests per
round. Cronet ran in an Android 16 emulator via `10.0.2.2`, with 40 buffered
requests and eight streamed 4 MiB requests per round.

## What explained the original comparison

The earlier Lab enabled engine diagnostics and used the separate
`cupertino_http` wrapper for the direct URLSession reference. The matched
pre-change comparison did not reproduce the reported 310 µs median gap.
It recorded a paired difference of −24.5 µs. Differences of this size varied
between runs. The stage profile recorded 314 µs p50 between dispatch and headers
and 53 µs for body consumption. Preparation, queueing, dispatch, and finalization
each contributed only a few microseconds.

On the optimized path, the engine uses one cancellation waiter for sequential
phases. The URLSession adapter can read ahead by a bounded amount for small
identity responses, and the engine can reuse native-owned bytes and immutable
headers. Dart IO uses a shared response stream for body delivery, cancellation,
and backpressure. Cronet replies from its worker and skips the optional native
metrics listener when diagnostics are disabled.

The earlier Cronet run through ADB reverse observed 16.6 ms p50 to headers and
33.4 ms for body consumption. The replacement run also changed to the emulator
host alias and used a smaller transfer payload. Its absolute improvement therefore
includes the change in the route as well as the bridge changes.

## Paired results

| Adapter | Engine p50 delta | Relative p50 delta | Engine p95 delta | Direct throughput |
| --- | ---: | ---: | ---: | ---: |
| URLSession | 2.5 µs | 0.7% | -1.0 µs | 99.0% |
| Dart IO | 4.5 µs | 6.1% | 0.0 µs | 100.8% |
| Dart IO · 4 concurrent | 8.0 µs | 6.2% | 31.0 µs | 104.1% |
| Dart IO · HTTPS | 0.5 µs | 0.2% | 18.5 µs | 99.7% |
| Cronet · Android emulator | 43.0 µs | 3.4% | -20.5 µs | 103.6% |

Paired deltas are computed within rounds. The absolute table shows the median
of each client’s six round-level results. Small signed differences can be
within host scheduling variation. The CI gate uses the two sequential
cleartext macOS rows. Android qualification on physical hardware remains open.

## Absolute results

Latency is for buffered reads. CPU and throughput cover a streaming round,
with RSS sampled above the round's starting value. Native block deltas are
live allocation counts at round boundaries and can be negative after
reclamation. Android reports CPU and RSS.

| Adapter | Client | p50 / p95 / p99 (µs) | CPU (ms) | MiB/s | RSS delta (MiB) | Native block delta |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| URLSession | direct | 357.5 / 416.0 / 482.5 | 361.9 | 3834.4 | 4.1 | -47148.0 |
| URLSession | engine | 362.5 / 441.5 / 604.5 | 358.9 | 3758.4 | 6.9 | -42612.5 |
| URLSession | diagnostics | 341.0 / 421.5 / 580.5 | 356.9 | 3847.1 | 4.9 | -49668.0 |
| URLSession | http | 77.5 / 111.0 / 148.0 | 144.9 | 5022.1 | 59.8 | -97.0 |
| URLSession | dio | 113.5 / 151.5 / 179.0 | 141.4 | 4858.7 | 91.8 | -70.5 |
| Dart IO | direct | 73.5 / 107.0 / 156.0 | 168.1 | 4888.6 | 65.8 | 89.0 |
| Dart IO | engine | 77.0 / 117.0 / 153.5 | 163.8 | 4807.7 | 51.2 | 101.0 |
| Dart IO | diagnostics | 80.0 / 120.0 / 160.0 | 177.2 | 4563.8 | 56.8 | 191.0 |
| Dart IO | http | 74.0 / 115.5 / 150.5 | 179.6 | 4542.8 | 54.0 | 107.5 |
| Dart IO | dio | 110.0 / 163.5 / 203.0 | 159.0 | 4559.4 | 52.2 | 115.0 |
| Dart IO · 4 concurrent | direct | 121.0 / 212.5 / 292.5 | 170.0 | 5147.9 | 32.8 | 653.0 |
| Dart IO · 4 concurrent | engine | 130.5 / 261.5 / 357.5 | 161.9 | 5220.2 | 54.4 | 711.0 |
| Dart IO · 4 concurrent | diagnostics | 116.5 / 221.0 / 333.0 | 154.8 | 5340.6 | 52.5 | 535.0 |
| Dart IO · 4 concurrent | http | 132.5 / 237.5 / 433.0 | 178.0 | 4691.3 | 20.1 | 642.0 |
| Dart IO · 4 concurrent | dio | 236.0 / 360.5 / 538.0 | 154.2 | 4937.3 | 66.6 | 125.5 |
| Dart IO · HTTPS | direct | 275.5 / 426.5 / 1463.0 | 2541.5 | 118.4 | 0.1 | 106.5 |
| Dart IO · HTTPS | engine | 295.5 / 448.5 / 741.0 | 2550.1 | 117.5 | 0.1 | -29.5 |
| Dart IO · HTTPS | diagnostics | 315.5 / 557.0 / 892.0 | 2564.4 | 116.4 | 0.2 | 112.0 |
| Dart IO · HTTPS | http | 738.0 / 1615.0 / 9497.5 | 9019.0 | 30.6 | 0.1 | 55.5 |
| Dart IO · HTTPS | dio | 843.0 / 1717.5 / 4862.5 | 9167.0 | 29.5 | 0.0 | -104.5 |
| Cronet · Android emulator | direct | 1197.0 / 1864.0 / 2298.5 | 790.7 | 16.7 | 2.1 | — |
| Cronet · Android emulator | engine | 1202.5 / 1621.0 / 2006.0 | 768.7 | 17.0 | 2.8 | — |
| Cronet · Android emulator | diagnostics | 1154.0 / 1734.5 / 2066.5 | 715.0 | 17.6 | 2.6 | — |
| Cronet · Android emulator | http | 360.0 / 616.5 / 906.0 | 222.7 | 22.6 | 0.1 | — |
| Cronet · Android emulator | dio | 659.0 / 897.0 / 1298.5 | 198.0 | 24.0 | 0.0 | — |

## Stage profile

These are p50 readings for the diagnostics-on client. Adapter time includes
native processing and server wait. Observer callback time is outside these
spans and is included in diagnostics-on end-to-end measurements.

| Adapter | Prepare | Queue | Dispatch | Adapter to headers | Body setup | Body | Finalize |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| URLSession | 0 µs | 0 µs | 0 µs | 283 µs | 2 µs | 51 µs | 2 µs |
| Dart IO | 0 µs | 0 µs | 0 µs | 74 µs | 2 µs | 3 µs | 0 µs |
| Dart IO · 4 concurrent | 0 µs | 0 µs | 0 µs | 115 µs | 2 µs | 2 µs | 0 µs |
| Dart IO · HTTPS | 0 µs | 0 µs | 0 µs | 328 µs | 3 µs | 4 µs | 0 µs |
| Cronet · Android emulator | 1 µs | 0 µs | 0 µs | 586 µs | 3 µs | 542 µs | 1 µs |

The Lab TLS fixture served both HTTP/2 and HTTP/3 with certificate validation
in protocol probes. The measured Dart IO HTTPS workload uses HTTP/1.1.
The shorter 4 MiB HTTPS checks recorded 94.0% before the Dart IO stream change
and 94.9% after. See the [benchmark instructions](README.md) for trusted
HTTPS endpoints, network shaping, and release commands.

## Optional feature regression check

The Apple M4 Pro macOS host ran the full release gate with Flutter 3.47.2
after the opt-in features were added. Each adapter used six alternating rounds
of 200 sequential buffered 1 KiB requests and 32 streamed 16 MiB requests
per client against the same unshaped HTTP loopback fixture. The engine used
its ordinary request path with the new features disabled.

| Adapter | Paired p50 overhead | Paired p95 overhead | Paired native throughput | Gate |
| --- | ---: | ---: | ---: | --- |
| Dart IO | 0.0 µs | −8.0 µs | 104.2% | Pass |
| URLSession | −9.0 µs | −14.0 µs | 100.3% | Pass |

Small signed differences are within the variability observed across rounds.

| Adapter | Client | p50 / p95 / p99 (µs) | MiB/s | CPU (ms) | Peak RSS delta (MiB) | Live native block delta |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Dart IO | direct | 75.0 / 132.0 / 164.5 | 4457.9 | 176.3 | 64.4 | 62.5 |
| Dart IO | engine | 78.5 / 127.5 / 170.0 | 4805.5 | 160.9 | 58.7 | 142.0 |
| Dart IO | diagnostics | 84.0 / 136.5 / 184.0 | 4182.2 | 195.4 | 43.1 | 63.0 |
| URLSession | direct | 343.0 / 399.5 / 515.5 | 3886.0 | 351.7 | 4.8 | −37675.0 |
| URLSession | engine | 335.0 / 408.5 / 516.0 | 3906.8 | 357.1 | 2.1 | −33433.5 |
| URLSession | diagnostics | 333.0 / 401.5 / 525.0 | 3846.6 | 357.7 | 5.6 | −43024.0 |

Latency is for buffered reads. Throughput, CPU, RSS, and live allocation
deltas describe streaming rounds. Each column shows the median of six
round-level measurements. Block deltas count live native allocations at
round boundaries and can be negative after reclamation.

## Encrypted cache boundary

Release measurements on the Apple M4 Pro macOS host used Flutter 3.47.2,
real temporary filesystem stores, and a fixed in-process response. Each
workload used 20 warm-up iterations and 100 measured requests. The benchmark
uses an ephemeral key provider to isolate file I/O and encryption costs from
key-vault initialization.

| Payload | Cache mode | Fresh-hit p50 / p95 | Expired replacement p50 / p95 |
| --- | --- | ---: | ---: |
| 1 KiB | Typed memory | 16 / 18 µs | 20 / 23 µs |
| 1 KiB | Unencrypted filesystem | 137 / 190 µs | 663 / 899 µs |
| 1 KiB | Encrypted filesystem | 179 / 226 µs | 773 / 922 µs |
| 1 KiB | Warm memory and encrypted filesystem | 15 / 17 µs | 604 / 783 µs |
| 128 KiB | Typed memory | 15 / 17 µs | 45 / 127 µs |
| 128 KiB | Unencrypted filesystem | 555 / 592 µs | 2.02 / 2.20 ms |
| 128 KiB | Encrypted filesystem | 1.34 / 1.87 ms | 4.82 / 5.44 ms |
| 128 KiB | Warm memory and encrypted filesystem | 15 / 15 µs | 3.50 / 3.99 ms |
| 1 MiB | Typed memory | 16 / 16 µs | 117 / 356 µs |
| 1 MiB | Unencrypted filesystem | 4.23 / 4.51 ms | 12.95 / 14.77 ms |
| 1 MiB | Encrypted filesystem | 9.97 / 11.01 ms | 32.19 / 34.12 ms |
| 1 MiB | Warm memory and encrypted filesystem | 17 / 20 µs | 24.21 / 30.53 ms |

All fresh hits dispatched zero requests. Each expired replacement workload
dispatched 100. The uncached 1 KiB fixture path measured 6 µs p50 and 7 µs p95.
The warm two-tier lookup avoided disk and encryption at every payload size.

The separate uncached release gate passed for both desktop adapters after the
storage changes. Dart IO measured 4 µs paired median overhead and 98.6% of
direct sustained throughput. URLSession measured −8 µs and 104.8%. Small
signed differences are within the variation across benchmark rounds.

## Binary records and metadata index

Compared the encrypted JSON/Base64 implementation against the binary body
and metadata implementation on Apple M4 Pro macOS with Flutter 3.47.2.
The same release benchmark used temporary filesystem stores, 20 warm-ups,
100 timed samples per workload, and an ephemeral key provider. All fresh
cache hit workloads made zero upstream requests.

| Encrypted disk hit | Before p50 / p95 / p99 (µs) | After p50 / p95 / p99 (µs) | File bytes before | File bytes after |
| --- | ---: | ---: | ---: | ---: |
| 1 KiB | 172 / 221 / 264 | 181 / 215 / 243 | 2,088 | 1,299 |
| 10 KiB | 214 / 289 / 429 | 121 / 151 / 158 | 18,472 | 10,515 |
| 100 KiB | 1,060 / 1,197 / 1,376 | 171 / 211 / 218 | 182,312 | 102,675 |
| 500 KiB | 5,125 / 5,570 / 5,810 | 512 / 544 / 589 | 910,488 | 512,275 |
| 1 MiB | 9,252 / 9,878 / 10,091 | 791 / 1,281 / 1,436 | 1,864,400 | 1,048,851 |

| 100 fresh hits, 1 MiB | Before | After |
| --- | ---: | ---: |
| Encrypted disk hits/s | 108 | 1,160 |
| Encrypted disk process CPU | 1,118 ms | 108 ms |
| Encrypted disk live native block delta | 0 | 11 |
| Encrypted disk RSS delta | +459 kB | −10,863 kB |
| Warm two-tier p50 / p95 (µs) | 17 / 18 | 14 / 14 |
| Warm two-tier hits/s | 58,275 | 65,147 |
| Warm two-tier process CPU | 2.29 ms | 1.82 ms |
| Warm two-tier live native block delta | 0 | −4 |

Live native allocation and RSS deltas describe the measured process at
workload boundaries, including reclamation. Cumulative Dart allocations
remain unmeasured. The string-store control removed filesystem I/O and
measured codec and bookkeeping together. Its 1 MiB hit p95 fell from
3.43 ms to 2.12 ms. With a 16-entry quota, 120 unique 1 KiB inserts evicted
104 entries, retained 20,736 physical bytes, and measured 1.06 ms p50
and 1.35 ms p95. The baseline had no comparable persistent eviction policy.

Typed memory lookup for 1 KiB was 17 µs p50 in both builds, with p95 moving
from 18 µs to 19 µs. The uncached 1 KiB in-process workload measured
5 µs p50 and 7 µs p95 in both builds.


| Uncached native gate | Before paired p50 overhead | After paired p50 overhead | Before throughput vs. direct | After throughput vs. direct |
| --- | ---: | ---: | ---: | ---: |
| Dart IO | 4.0 µs | 5.0 µs | 97.91% | 101.60% |
| URLSession | −13.5 µs | −2.5 µs | 109.27% | 98.03% |

Both optimized builds cleared the unchanged gate in the paired follow-up.
An initial optimized Dart IO run under concurrent host activity measured
94.11% throughput while URLSession passed at 101.61%. The baseline Dart IO
follow-up also missed the 98% threshold. The small-request latencies were
stable, while the sustained-throughput ratio varied across runs.
