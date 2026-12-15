import 'package:drift/drift.dart';

// Database is disabled on web - the app uses API for all data
// This avoids sql.js loading issues and keeps the web bundle smaller
QueryExecutor openConnection() {
  throw UnsupportedError(
    'Local database is not supported on web. '
    'The app uses the API for all data operations.',
  );
}
