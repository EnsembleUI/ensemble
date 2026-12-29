import 'models.dart';
import 'transfers.dart';

DownloadTarget fileTarget(String path) {
  throw const NetworkFailure(
    FailureKind.policy,
    'Use a stream sink in the browser.',
  );
}
