/// Platform-aware HTTP, caching, transfers, and real-time networking.
library;

export 'src/cache.dart'
    show
        CacheIdentityPolicy,
        CacheEntryInfo,
        CacheStatistics,
        CacheUpdate,
        PersistentCacheLimits;
export 'src/engine.dart'
    show
        NetworkEngine,
        NetworkTask,
        RequestInterceptor,
        OfflineNetworkEngine,
        PollingNetworkEngine,
        PollingPolicy,
        WireBatchNetworkEngine,
        WireBatcher,
        BatchCodec,
        BatchItem,
        ProgressiveNetworkEngine,
        ProgressiveResponse,
        NdjsonDecoder,
        CsvDecoder,
        NetworkHealthEngine,
        NetworkHealthReport,
        NetworkHealthTarget,
        NetworkHealthResult,
        NetworkHealthStatus,
        HealthProbe,
        HealthProbeStatus,
        DeltaNetworkEngine,
        DeltaSynchronizer,
        DeltaStrategy,
        DeltaSnapshot;
export 'src/models.dart'
    hide cachedResponse, ownedResponse, requestForTransport;
export 'src/persistence.dart'
    show
        NetworkPersistence,
        PlatformStorageKeyProvider,
        StorageEncryptionKey,
        StorageKeyProvider;
export 'src/realtime.dart' show SseEvent, SocketSession, SocketState;
export 'src/storage.dart';
export 'src/transfers.dart'
    show DownloadTarget, TransferProgress, fileDownloadTarget;
export 'src/transport.dart';
