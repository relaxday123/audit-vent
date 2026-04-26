// This is the unsupported fallback — should never be imported directly.
// Dart's conditional imports will pick native.dart or web.dart instead.
import 'package:drift/drift.dart';

QueryExecutor openConnection() {
  throw UnsupportedError('No suitable database implementation found.');
}
