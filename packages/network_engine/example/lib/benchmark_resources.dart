import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

final class _Timeval extends Struct {
  @Long()
  external int seconds;

  @Long()
  external int microseconds;
}

final class _ResourceUsage extends Struct {
  external _Timeval user;
  external _Timeval system;

  @Array(14)
  external Array<Long> remaining;
}

final class _MallocStatistics extends Struct {
  @UnsignedInt()
  external int blocks;
  @Size()
  external int bytes;
  @Size()
  external int maxBytes;
  @Size()
  external int reservedBytes;
}

typedef _GetUsage = Int Function(Int, Pointer<_ResourceUsage>);
typedef _MallocStats = Void Function(Pointer<Void>, Pointer<_MallocStatistics>);

class BenchmarkResources {
  BenchmarkResources() {
    final libc = DynamicLibrary.process();
    if (!Platform.isWindows) {
      _usage = libc
          .lookupFunction<
            _GetUsage,
            int Function(int, Pointer<_ResourceUsage>)
          >('getrusage');
    }
    if (Platform.isMacOS) {
      _heap = libc
          .lookupFunction<
            _MallocStats,
            void Function(Pointer<Void>, Pointer<_MallocStatistics>)
          >('malloc_zone_statistics');
    }
  }

  int Function(int, Pointer<_ResourceUsage>)? _usage;
  void Function(Pointer<Void>, Pointer<_MallocStatistics>)? _heap;
  final _usageBuffer = calloc<_ResourceUsage>();
  final _heapBuffer = calloc<_MallocStatistics>();

  int? cpuMicros() {
    final usage = _usage;
    if (usage == null || usage(0, _usageBuffer) != 0) return null;
    final user = _usageBuffer.ref.user;
    final system = _usageBuffer.ref.system;
    return (user.seconds + system.seconds) * Duration.microsecondsPerSecond +
        user.microseconds +
        system.microseconds;
  }

  ({int? nativeBlocks, int? nativeBytes}) allocationSnapshot() {
    final heap = _heap;
    if (heap == null) return (nativeBlocks: null, nativeBytes: null);
    heap(nullptr, _heapBuffer);
    return (
      nativeBlocks: _heapBuffer.ref.blocks,
      nativeBytes: _heapBuffer.ref.bytes,
    );
  }

  void close() {
    calloc.free(_usageBuffer);
    calloc.free(_heapBuffer);
  }
}
