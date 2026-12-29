# Quick start

```dart
import 'package:network_engine/network_engine.dart';

Future<String> loadPage(Uri uri) async {
  final engine = NetworkEngine();
  try {
    final response = await engine.get(uri.toString());
    return response.text;
  } finally {
    await engine.close();
  }
}
```

See the Flutter Lab under `example/lib` for live latency, transfer,
coalescing and cache measurements.
