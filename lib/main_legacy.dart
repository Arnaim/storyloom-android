import 'package:flutter/widgets.dart';

import 'legacy_app.dart';

/// Source-compatible v1 entry point. The stable main branch remains the normal
/// legacy build; no v1 database is opened by the v2 default entry point.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LegacyStoryloomApp());
}
