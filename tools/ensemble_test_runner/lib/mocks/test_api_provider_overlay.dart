import 'dart:async';

import 'package:ensemble/framework/apiproviders/api_provider.dart';
import 'package:ensemble/framework/apiproviders/http_api_provider.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble_test_runner/models/ensemble_test_models.dart';
import 'package:ensemble_test_runner/runner/live_async_call.dart';
import 'package:flutter/widgets.dart';
import 'package:yaml/yaml.dart';

/// Diagnostic record for one API invocation observed during a test.
class APICallRecord {
  final Stopwatch _requestStopwatch = Stopwatch();
  bool _requestStarted = false;
  final String name;
  final YamlMap apiDefinition;
  final DateTime timestamp;

  /// Top-level step index (0-based) active when the call started, if any.
  final int? stepIndex;
  int? completionStepIndex;
  DateTime? completedAt;
  bool _pendingObservedAtStepEnd = false;
  bool? mocked;
  int? statusCode;
  String? error;
  Object? responseBody;
  bool completed = false;
  int? providerDurationMs;
  String? type;
  String? resolvedUrl;
  Map<String, dynamic>? resolvedHeaders;
  Map<String, dynamic>? resolvedParameters;
  dynamic resolvedBody;

  /// Whether the invocation has produced either a response or an error.
  bool get isCompleted => completed || statusCode != null || error != null;

  /// Marks when the runner dispatches the request to its provider.
  void markRequestStarted() {
    if (_requestStarted) return;
    _requestStarted = true;
    _requestStopwatch.start();
  }

  bool get hasRequestStarted => _requestStarted;

  bool get wasPendingAtStepEnd => _pendingObservedAtStepEnd;

  void markCompleted() {
    if (_requestStopwatch.isRunning) {
      _requestStopwatch.stop();
      providerDurationMs = _requestStopwatch.elapsedMilliseconds;
    }
  }

  void observeStepEnd(int stepIndex) {
    if (this.stepIndex == stepIndex && !isCompleted) {
      _pendingObservedAtStepEnd = true;
    }
  }

  APICallRecord({
    required this.name,
    required this.apiDefinition,
    required this.timestamp,
    this.stepIndex,
    this.mocked,
    this.statusCode,
    this.error,
    this.responseBody,
    this.type,
    this.resolvedUrl,
    this.resolvedHeaders,
    this.resolvedParameters,
    this.resolvedBody,
  });
}

/// In-memory API call collection used by reports and assertions.
class ApiCallRecorder {
  final List<APICallRecord> calls = [];

  int callCount(String apiName) => calls.where((c) => c.name == apiName).length;

  List<APICallRecord> callsFor(String apiName) =>
      calls.where((c) => c.name == apiName).toList();

  void record(APICallRecord call) => calls.add(call);

  void reset() => calls.clear();

  void observeStepEnd(int stepIndex) {
    for (final call in calls) {
      call.observeStepEnd(stepIndex);
    }
  }
}

/// Test provider overlay: observes API calls, applies test overrides, otherwise delegates.
/// HTTP provider that applies test mocks and delegates all other calls.
///
/// The overlay keeps the real Ensemble provider contract, so applications can
/// exercise their normal API actions while tests replace only selected APIs.
class TestApiProviderOverlay extends HTTPAPIProvider {
  TestApiProviderOverlay({
    required Map<String, MockAPIResponse> mocks,
    HTTPAPIProvider? delegate,
    ApiCallRecorder? recorder,
    this.stepIndexProvider,
    this.requireMock = false,
  })  : _mocks = mocks,
        _delegate = delegate ?? HTTPAPIProvider(),
        recorder = recorder ?? ApiCallRecorder();

  final Map<String, MockAPIResponse> _mocks;
  final bool requireMock;
  String? missingMock;
  HTTPAPIProvider _delegate;
  HTTPAPIProvider get delegate => _delegate;
  final ApiCallRecorder recorder;
  Future<T?> Function<T>(Future<T> Function())? liveAsyncRunner;

  /// Returns the active top-level step index for attribution, if any.
  int? Function()? stepIndexProvider;
  final Map<String, int> _mockCallIndexes = {};

  List<APICallRecord> get calls => recorder.calls;

  int callCount(String apiName) => recorder.callCount(apiName);

  List<APICallRecord> callsFor(String apiName) => recorder.callsFor(apiName);

  bool hasMock(String apiName) => _mocks.containsKey(apiName);

  void bindHttpDelegate(HTTPAPIProvider delegate) {
    _delegate = delegate;
  }

  void setMock(String apiName, MockAPIResponse response) {
    _mocks[apiName] = response;
    _mockCallIndexes.remove(apiName);
  }

  void resetCalls() => recorder.reset();

  void clearMocks() {
    _mocks.clear();
    _mockCallIndexes.clear();
  }

  final Map<String, Exception> _forcedExceptions = {};

  void setApiException(String apiName, Exception error) {
    _forcedExceptions[apiName] = error;
  }

  void clearApiExceptions() => _forcedExceptions.clear();

  bool get hasPendingLiveCalls => LiveAsyncCallSupport.hasPendingLiveCalls;

  int get pendingLiveCallCount => LiveAsyncCallSupport.pendingLiveCallCount;

  int get completedLiveCallCount => LiveAsyncCallSupport.completedLiveCallCount;

  DateTime? get lastLiveCallCompletedAt =>
      LiveAsyncCallSupport.lastLiveCallCompletedAt;

  Future<void>? pendingLiveCallsSnapshot() =>
      LiveAsyncCallSupport.pendingLiveCallsSnapshot();

  Future<void> waitForLiveCalls() => LiveAsyncCallSupport.waitForLiveCalls();

  @override
  Future<void> init(String appId, Map<String, dynamic> config) =>
      _delegate.init(appId, config);

  @override
  Future<HttpResponse> invokeApi(
    BuildContext context,
    YamlMap api,
    DataContext eContext,
    String apiName,
  ) async {
    final response = await invokeApiWithDelegate(
      _delegate,
      context,
      api,
      eContext,
      apiName,
    );
    if (response is HttpResponse) {
      return response;
    }
    return HttpResponse.fromBody(
      response.body,
      response.headers?.map((k, v) => MapEntry(k, v.toString())),
      response.statusCode,
      response.reasonPhrase,
      response.apiState,
    );
  }

  Future<Response> invokeApiWithDelegate(
    APIProvider delegate,
    BuildContext context,
    YamlMap api,
    DataContext eContext,
    String apiName,
  ) async {
    final String type;
    final delegateTypeStr = delegate.runtimeType.toString();
    if (delegateTypeStr.contains('Firestore')) {
      type = 'firestore';
    } else if (delegateTypeStr.contains('Functions') ||
        delegateTypeStr.contains('Function')) {
      type = 'functions';
    } else {
      type = 'api';
    }

    final String? resolvedUrl;
    if (type == 'firestore') {
      final rawPath = api['path'] ?? api['firestore']?['path'] ?? '';
      resolvedUrl = eContext.eval(rawPath)?.toString();
    } else if (type == 'functions') {
      final rawName = api['name'] ?? api['function']?['name'] ?? '';
      resolvedUrl = eContext.eval(rawName)?.toString();
    } else {
      final rawUrl = api['url'] ?? api['uri'] ?? '';
      resolvedUrl = HTTPAPIProvider.resolveUrl(eContext, rawUrl.toString());
    }

    final rawHeaders = api['headers'] ??
        api['firestore']?['headers'] ??
        api['function']?['headers'];
    final rawParams = api['parameters'] ??
        api['query'] ??
        api['firestore']?['parameters'] ??
        api['firestore']?['query'] ??
        api['function']?['parameters'] ??
        api['function']?['query'];
    final rawBody = api['body'] ??
        api['data'] ??
        api['firestore']?['body'] ??
        api['firestore']?['data'] ??
        api['function']?['body'] ??
        api['function']?['data'];

    final resolvedHeaders =
        _resolveValue(rawHeaders, eContext) as Map<String, dynamic>?;
    final resolvedParameters =
        _resolveValue(rawParams, eContext) as Map<String, dynamic>?;
    final resolvedBody = _resolveValue(rawBody, eContext);

    final stepIndex = stepIndexProvider?.call();
    final forced = _forcedExceptions[apiName];
    if (forced != null) {
      final record = APICallRecord(
        name: apiName,
        apiDefinition: api,
        timestamp: DateTime.now(),
        stepIndex: stepIndex,
        mocked: false,
        error: forced.toString(),
        type: type,
        resolvedUrl: resolvedUrl,
        resolvedHeaders: resolvedHeaders,
        resolvedParameters: resolvedParameters,
        resolvedBody: resolvedBody,
      )..markRequestStarted();
      record.markCompleted();
      recorder.record(record);
      throw forced;
    }

    final record = APICallRecord(
      name: apiName,
      apiDefinition: api,
      timestamp: DateTime.now(),
      stepIndex: stepIndex,
      type: type,
      resolvedUrl: resolvedUrl,
      resolvedHeaders: resolvedHeaders,
      resolvedParameters: resolvedParameters,
      resolvedBody: resolvedBody,
    );
    recorder.record(record);

    final mock = _mocks[apiName];
    if (mock == null) {
      if (requireMock) {
        final message = 'Global action called API "$apiName" without a mock.';
        missingMock ??= message;
        record
          ..error = message
          ..completed = true
          ..mocked = false;
        throw StateError(message);
      }
      final response = await _invokeLiveDelegate(
        delegate,
        context,
        api,
        eContext,
        apiName,
        record,
      );
      _completeRecord(record, response, mocked: false);
      return response;
    }

    final response = _nextMockResponse(apiName, mock);
    record.markRequestStarted();
    if (response.delayMs != null && response.delayMs! > 0) {
      await Future<void>.delayed(Duration(milliseconds: response.delayMs!));
    }

    if (delegate is HTTPAPIProvider) {
      final runtimeResponse = await delegate.invokeMockAPI(
          eContext, _toRuntimeMockResponse(response));
      _completeRecord(record, runtimeResponse, mocked: true);
      return runtimeResponse;
    }
    final runtimeResponse = HttpResponse.fromBody(
      response.body,
      response.headers,
      response.statusCode,
      null,
      APIState.success,
    );
    _completeRecord(record, runtimeResponse, mocked: true);
    return runtimeResponse;
  }

  void _completeRecord(
    APICallRecord record,
    Response response, {
    required bool mocked,
  }) {
    // Firestore and other non-HTTP providers use Response directly and do not
    // assign an HTTP status code. Their successful calls were therefore left
    // looking in-flight forever, making waitForApi time out in integration
    // mode even after the native Firebase plugin returned.
    record.markCompleted();
    record.completed = true;
    record.completionStepIndex = stepIndexProvider?.call();
    record.completedAt = DateTime.now();
    record.mocked = mocked;
    record.statusCode = response.statusCode;
    record.responseBody = response.body;
    if (!response.isOkay) {
      record.error = response.reasonPhrase ?? response.body?.toString();
    }
  }

  MockAPIResponse _nextMockResponse(String apiName, MockAPIResponse mock) {
    final responses = mock.responses;
    if (responses.isEmpty) return mock;

    final index = _mockCallIndexes[apiName] ?? 0;
    _mockCallIndexes[apiName] = index + 1;
    return responses[index < responses.length ? index : responses.length - 1];
  }

  Future<Response> _invokeLiveDelegate(
    APIProvider delegate,
    BuildContext context,
    YamlMap api,
    DataContext eContext,
    String apiName,
    APICallRecord record,
  ) async {
    final runner = liveAsyncRunner;
    Future<Response> call() {
      record.markRequestStarted();
      return delegate.invokeApi(context, api, eContext, apiName);
    }

    if (runner != null) {
      try {
        final response = await _runLiveApiCall<Response>(call);
        if (response != null) {
          return response;
        }
        return HttpResponse.fromBody(
          'Live API call did not return a response.',
          {'Content-Type': 'text/plain'},
          500,
          'Internal Server Error',
          APIState.error,
        );
      } catch (error) {
        return HttpResponse.fromBody(
          'Unexpected error: $error.',
          {'Content-Type': 'text/plain'},
          500,
          'Internal Server Error',
          APIState.error,
        );
      }
    }

    return call();
  }

  Future<T?> _runLiveApiCall<T>(Future<T> Function() call) {
    LiveAsyncCallSupport.runner ??= liveAsyncRunner;
    return LiveAsyncCallSupport.run(call);
  }

  @override
  Future<HttpResponse> invokeMockAPI(DataContext eContext, dynamic mock) =>
      _delegate.invokeMockAPI(eContext, mock);

  /// Same instance as config — keeps call recording aligned with [EnsembleTestContext].
  @override
  TestApiProviderOverlay clone() => this;

  dynamic _resolveValue(dynamic value, DataContext eContext) {
    if (value == null) return null;
    if (value is String) {
      return eContext.eval(value);
    }
    if (value is Map) {
      final result = <String, dynamic>{};
      value.forEach((k, v) {
        result[k.toString()] = _resolveValue(v, eContext);
      });
      return result;
    }
    if (value is List) {
      return value.map((item) => _resolveValue(item, eContext)).toList();
    }
    return value;
  }

  @override
  void dispose() => _delegate.dispose();
}

/// Delegates to a real provider unless `host` has a test override for the API name.
class TestApiOverlay implements APIProvider {
  TestApiOverlay(this._host, this._delegate);

  final TestApiProviderOverlay _host;
  final APIProvider _delegate;
  APIProvider get delegate => _delegate;

  @override
  Future<void> init(String appId, Map<String, dynamic> config) =>
      _delegate.init(appId, config);

  @override
  Future<Response> invokeApi(
    BuildContext context,
    YamlMap api,
    DataContext eContext,
    String apiName,
  ) {
    return _host.invokeApiWithDelegate(
      _delegate,
      context,
      api,
      eContext,
      apiName,
    );
  }

  @override
  Future<Response> invokeMockAPI(DataContext eContext, dynamic mock) =>
      _delegate.invokeMockAPI(eContext, mock);

  @override
  TestApiOverlay clone() => TestApiOverlay(_host, _delegate.clone());

  @override
  void dispose() => _delegate.dispose();
}

Map<String, dynamic> _toRuntimeMockResponse(MockAPIResponse mock) {
  return <String, dynamic>{
    'body': mock.body,
    if (mock.headers != null) 'headers': mock.headers,
    'statusCode': mock.statusCode,
  };
}
