# Benchmarks

[Measured release results](RESULTS.md) cover the matched transport investigation.

Run the in-process benchmark from the example directory on a native Flutter desktop host.

```sh
flutter pub get
flutter run -d macos --release -t lib/engine_benchmark.dart
```

Capture p50 and p95 for the fake transport baseline, engine, and warm cache.
Record the host, SDK, mode, sample count, and background load. For a native
release-mode comparison, use the Flutter Lab with `flutter run --release` and
record the device and target. The 1 ms p95 overhead and cache values are
targets. Measure startup workloads separately for the 20–30% hypothesis.

Start a local server with `dart run benchmark/lab_server.dart` and input
`http://127.0.0.1:8088/bytes/1024` in the desktop Lab. Use a reachable HTTPS
server on physical devices or an HTTPS-hosted browser. Keep endpoint, payload,
and network constant between client runs. Compare cold and warm trials
separately and account for browser cache reuse. For protocol verification use
a controlled TLS endpoint with ALPN and HTTP/3 enabled, and record only
protocols explicitly reported by the adapter.

To profile download memory, run a release build against
`/bytes/16777216` and `/bytes/268435456` into a file or a draining sink.
Compare peak process memory at both payload sizes. Use a streaming sink when
collecting diagnostics to avoid retaining the body or all diagnostic events.

## Native transport probes

Run the opt-in integration suite from `example/` on an Apple or Android
target. Use a controlled, trusted HTTPS origin with a small 2xx response.
Set the expected ALPN protocol to `h2` or `h3`. For HTTP/3, the origin must
advertise an alternative service and accept QUIC over UDP. The test confirms
the protocol the adapter actually negotiated. Pass the endpoint's Base64
SHA-256 SPKI pin to exercise a valid pin and a deliberate mismatch.

```sh
flutter test integration_test/transport_probe_test.dart -d DEVICE \
  --dart-define=NETWORK_ENGINE_PROBE_URL=https://YOUR_TEST_ORIGIN/path \
  --dart-define=NETWORK_ENGINE_PROBE_PROTOCOL=h2 \
  --dart-define=NETWORK_ENGINE_PROBE_PIN=YOUR_SPKI_PIN
```

Run the automated memory workload with the same release benchmark entry point
and the fixture server running on the desktop host.

```sh
flutter run -d macos --release -t lib/engine_benchmark.dart \
  --dart-define=NETWORK_ENGINE_TRANSFER_ORIGIN=http://127.0.0.1:8088
```

## Release regression gate

The macOS CI matrix compares Dart IO and URLSession. Each engine is compared with
a second instance of the **same adapter**. The Android release runner uses the
same setup for Cronet. Both use the same request headers, redirect settings,
connection reuse, fixture, and sequential workload. Cache, retries, and adaptive scheduling are disabled. The suite also measures a
second engine with diagnostics enabled. Dio and `package:http` run the same
workloads as reference clients.

From this package directory, start the fixture in one terminal.

```sh
dart benchmark/lab_server.dart 28089
```

In another terminal, from the package directory, build and run the release
executable. The command exits nonzero if a budget fails.

```sh
cd example
flutter pub get
flutter build macos --release -t lib/engine_benchmark.dart \
  --dart-define=NETWORK_ENGINE_NATIVE_ORIGIN=http://127.0.0.1:28089
NETWORK_ENGINE_BENCHMARK_GATE=true NETWORK_ENGINE_BENCHMARK_TRANSPORT=urlSession \
  build/macos/Build/Products/Release/network_engine_lab.app/Contents/MacOS/network_engine_lab
```

Each client warms its connection. The runner then pairs each buffered
workload and each streaming workload back to back for the engine and direct
adapter, reversing client order each round. Each streamed workload is split
into two blocks and reverses order between them to balance host drift. The
diagnostics, Dio, and
`package:http` workloads run separately from the measured pairs. The local
default is six rounds and hosted macOS CI uses twelve. Set
`NETWORK_ENGINE_BENCHMARK_ROUNDS` to an even number of at least two to
reproduce either configuration. Each round uses 200 buffered 1 KiB requests
and 32 streamed 16 MiB requests. Reported streaming RSS is the larger
of the two block deltas. The streaming consumer counts bytes
without retaining the payload. All clients must receive the exact expected
size. The runner reports every paired throughput ratio and applies the
same budgets to the median of all pairs.

| Budget | Calculation |
| --- | --- |
| Engine overhead under 100 µs p50 | Median of paired differences between engine and direct adapter p50 latency for buffered reads |
| Engine overhead under 1,000 µs p95 | Median of paired differences between engine and direct adapter p95 latency for buffered reads |
| At least 98% native throughput | Median of paired engine-to-direct ratios for full-body streaming throughput |

Available transport names are `urlSession`, `dartIo`, `cronet`, and
`automatic`. Set `NETWORK_ENGINE_BENCHMARK_CONCURRENCY=4` for a concurrent
run with identical client concurrency. The CI budget uses the sequential
unshaped loopback run. Set `NETWORK_ENGINE_BENCHMARK_LARGE_REQUESTS` to
reduce the number of 16 MiB requests per round and
`NETWORK_ENGINE_BENCHMARK_SMALL_REQUESTS` to tune short-read samples on
slower devices. `NETWORK_ENGINE_BENCHMARK_LARGE_BYTES` sets the large payload
size per request for those runs.
The report includes the sample count per round and fails an enforced run
when any latency or throughput budget is missed.

The diagnostics-on run also reports p50, p95, and p99 for request preparation,
queueing, dispatch, adapter send through response headers, body setup,
body consumption, and finalization. Adapter time includes client and OS
processing. An idle scheduler can yield a time below the clock's 1 µs
display resolution.

The JSON Lines report records the host and adapter plus p50, p95, p99,
throughput, process CPU time and utilization, sampled peak RSS delta, and
macOS live native allocation count and bytes before and after each workload.
CPU utilization is relative to one core and can exceed 100%. Live native
allocation deltas reflect retained memory at the measurement boundaries.
They can be negative after reclamation. Native heap counters are reported
where available. Android reports process CPU and RSS.

For cumulative native allocation counts and allocation sizes, run separate
release captures. Use the same executable and fixture and compare the
Allocations instrument's **All Allocations** totals for each workload. Keep
instrumented timings separate from the regression gate. The native allocator
can observe Dart heap backing allocations. Individual Dart objects are
managed within that heap and aren't counted separately by Instruments.

```sh
benchmark_exe="$PWD/build/macos/Build/Products/Release/network_engine_lab.app/Contents/MacOS/network_engine_lab"
for client in direct engine; do
  NETWORK_ENGINE_BENCHMARK_CLIENT="$client" NETWORK_ENGINE_BENCHMARK_START_DELAY_MS=5000 \
    "$benchmark_exe" > "/tmp/network-engine-$client.jsonl" 2>&1 &
  benchmark_pid=$!
  xcrun xctrace record --no-prompt --template Allocations --time-limit 30s \
    --output "/tmp/network-engine-$client.trace" --attach "$benchmark_pid"
  wait "$benchmark_pid"
done
```


## HTTPS and simulated networks

`caddy run --config benchmark/Caddyfile --adapter caddyfile` proxies the
running loopback fixture. Use `https://localhost:28442/bytes/1024` for TLS
with HTTP/2 and `https://localhost:28443/bytes/1024` for an HTTP/3-capable
listener. The fixture leaves CA trust installation to the test environment.
Use a certificate already trusted by the client or provision the Caddy CA
on an isolated test device. The Lab can require HTTP/2 or HTTP/3 and shows a
failure if its probe cannot confirm the protocol. The release runner uses
`NETWORK_ENGINE_BENCHMARK_PROTOCOL=h2` or `h3` to check both adapters in
warm-up. This also works with caller-controlled HTTPS endpoints serving the
same payload routes.

For a Dart IO HTTPS release run, set `NETWORK_ENGINE_NATIVE_ORIGIN` to the
fixture HTTPS origin, `NETWORK_ENGINE_BENCHMARK_TRANSPORT=dartIo`, and
`NETWORK_ENGINE_BENCHMARK_CA_BASE64` to the base64-encoded fixture CA PEM. This adds the CA
to the benchmark process only. URLSession and Cronet use platform trust.

The Lab can run buffered requests with four or six in flight, toggle
diagnostics, or stream a large endpoint such as `/bytes/16777216`. Choose
**Fixture · mobile** for 45–65 ms added latency and a 6 MiB/s payload cap, or
**Fixture · constrained** for 140–190 ms and 768 KiB/s. The fixture supplies
deterministic jitter on each request and applies pacing on the server side.
Query parameters `?profile=mobile` and `?profile=constrained` enable the
same profiles outside the Lab.

## Cronet on an Android device

With the fixture running on the host, connect a device or emulator and run
from `example/`. The Lab manifest allows cleartext loopback traffic and
the Android emulator’s host alias. The package retains its normal transport
policies. On the emulator, use `http://10.0.2.2:28089` directly.

```sh
adb reverse tcp:28089 tcp:28089
flutter build apk --release -t lib/engine_benchmark.dart \
  --dart-define=cronetHttpNoPlay=true \
  --dart-define=NETWORK_ENGINE_NATIVE_ORIGIN=http://127.0.0.1:28089 \
  --dart-define=NETWORK_ENGINE_BENCHMARK_TRANSPORT=cronet \
  --dart-define=NETWORK_ENGINE_BENCHMARK_SMALL_REQUESTS=40 \
  --dart-define=NETWORK_ENGINE_BENCHMARK_LARGE_REQUESTS=4
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell am start -n com.ensembleui.network_engine_lab/.MainActivity
adb logcat -s flutter
```

Cronet still reports negotiated protocol with diagnostics disabled. Detailed
connection metrics are collected when diagnostics are enabled. Read until
`network_engine_benchmark_exit=0`. Emulator and ADB throughput
figures belong to that setup. Use a dedicated physical device and a trusted
local fixture to qualify a production Android performance budget.


## Cache storage boundary

Run the cache benchmark from `example/` with Flutter 3.47.2 on a desktop
host. It uses a fixed in-process transport and real temporary filesystem
stores, so network variability does not obscure storage costs.

```sh
flutter pub get
flutter build macos --release -t lib/cache_benchmark.dart
build/macos/Build/Products/Release/network_engine_lab.app/Contents/MacOS/network_engine_lab
```

The runner measures uncached requests, typed memory hits, explicitly
unencrypted persistence, AES-256-GCM persistence, and the warm memory tier of
an encrypted two-level cache. It exercises 1 KiB, 10 KiB, 100 KiB, 500 KiB, and 1 MiB responses
with 20 warm-up requests and 100 samples per workload. It reports p50, p95,
p99, upstream dispatch counts, request throughput, process CPU, native
allocation and RSS deltas, and physical file bytes. The serialized-memory
case runs the string-store path without filesystem I/O, which isolates the
combined codec and bookkeeping cost from disk latency. The quota test inserts
1 KiB responses with a 16-entry limit, verifying evictions and usage. An expired replacement includes the
cache lookup, fake transport dispatch, and record write. An ephemeral
benchmark key provider isolates encryption and file I/O from OS vault setup.
Use the native adapter release regression gate to measure the uncached
transport path separately.
