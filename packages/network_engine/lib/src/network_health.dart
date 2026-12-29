part of 'engine.dart';

/// Observable outcomes of an explicit health check.
enum NetworkHealthStatus {
  reachable,
  unexpectedStatus,
  timedOut,
  failed,
  policyBlocked,
}

/// Outcome of a caller-provided check of a platform or network condition.
enum HealthProbeStatus { passed, failed, unavailable }

/// Optional platform-specific evidence, such as interface state or DNS reachability.
typedef HealthProbe = FutureOr<HealthProbeStatus> Function(CancellationToken);

/// A named endpoint to probe using a HEAD request. Set the expected status
/// predicate for endpoints that indicate availability with other HTTP statuses.
class NetworkHealthTarget {
  const NetworkHealthTarget(this.name, this.uri, {this.acceptStatus});
  final String name;
  final Uri uri;
  final bool Function(int)? acceptStatus;
}

/// Evidence from one endpoint. Metrics are available only on supporting adapters.
class NetworkHealthResult {
  const NetworkHealthResult._(
    this.status,
    this.elapsed, {
    this.statusCode,
    this.metrics,
  });
  final NetworkHealthStatus status;
  final Duration elapsed;
  final int? statusCode;
  final TransportMetrics? metrics;
}

/// Results keyed by caller-defined names, without URLs or request data.
class NetworkHealthReport {
  NetworkHealthReport._(
    Map<String, NetworkHealthResult> endpoints,
    Map<String, HealthProbeStatus> probes,
  ) : endpoints = Map.unmodifiable(endpoints),
      probes = Map.unmodifiable(probes);
  final Map<String, NetworkHealthResult> endpoints;
  final Map<String, HealthProbeStatus> probes;
}

extension NetworkHealthEngine on NetworkEngine {
  /// Runs opt-in probes sequentially under one deadline. Endpoint checks skip
  /// redirects and caching and use the engine's TLS and transport policy.
  Future<NetworkHealthReport> checkHealth(
    Iterable<NetworkHealthTarget> targets, {
    Map<String, HealthProbe> probes = const {},
    Duration timeout = const Duration(seconds: 5),
    CancellationToken? cancellation,
  }) async {
    if (timeout <= Duration.zero) throw ArgumentError.value(timeout, 'timeout');
    _checkOpen();
    final endpoints = <String, NetworkHealthResult>{};
    final evidence = <String, HealthProbeStatus>{};
    final token = CancellationToken();
    final life = RequestLifetime(timeout, cancellation);
    _active.add(life);
    final stopProbes = life.abort.then((_) => token.cancel());
    unawaited(stopProbes);
    try {
      life.check();
      for (final target in targets) {
        if (endpoints.containsKey(target.name)) {
          throw ArgumentError('Health endpoint names must be unique.');
        }
        endpoints[target.name] = await _checkHealthEndpoint(
          target,
          life,
          token,
          timeout,
        );
      }
      for (final entry in probes.entries) {
        if (life.failure?.kind == FailureKind.timeout) {
          evidence[entry.key] = HealthProbeStatus.unavailable;
          continue;
        }
        life.check();
        try {
          evidence[entry.key] = await life.wait(
            Future.sync(() => entry.value(token)),
          );
        } catch (_) {
          if (life.isStopped && life.failure?.kind != FailureKind.timeout) {
            life.check();
          }
          evidence[entry.key] = HealthProbeStatus.unavailable;
        }
      }
      return NetworkHealthReport._(endpoints, evidence);
    } finally {
      token.cancel();
      _end(life);
    }
  }

  Future<NetworkHealthResult> _checkHealthEndpoint(
    NetworkHealthTarget target,
    RequestLifetime life,
    CancellationToken token,
    Duration timeout,
  ) async {
    final watch = Stopwatch()..start();
    try {
      life.check();
      final response = await send(
        NetworkRequest(
          'HEAD',
          target.uri,
          followRedirects: false,
          options: RequestOptions(timeout: timeout, cancellation: token),
        ),
      );
      await response.stream.drain<void>();
      life.check();
      final status = response.statusCode;
      final accepted =
          target.acceptStatus?.call(status) ?? (status >= 200 && status < 300);
      return NetworkHealthResult._(
        accepted
            ? NetworkHealthStatus.reachable
            : NetworkHealthStatus.unexpectedStatus,
        watch.elapsed,
        statusCode: status,
        metrics:
            response.completionMetrics?.call() ??
            TransportMetrics(
              protocol: response.protocol,
              dns: response.dnsTime,
              tcp: response.tcpTime,
              tls: response.tlsTime,
              reused: response.connectionReused,
            ),
      );
    } on NetworkFailure catch (error) {
      final kind = life.failure?.kind ?? error.kind;
      if (kind == FailureKind.closed || kind == FailureKind.cancelled) {
        life.check();
        rethrow;
      }
      return NetworkHealthResult._(switch (kind) {
        FailureKind.timeout => NetworkHealthStatus.timedOut,
        FailureKind.policy => NetworkHealthStatus.policyBlocked,
        _ => NetworkHealthStatus.failed,
      }, watch.elapsed);
    }
  }
}
