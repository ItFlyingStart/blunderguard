import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // A tap that hits nothing would otherwise only print a warning.
  WidgetController.hitTestWarningShouldBeFatal = true;
  // Tests copy lessons from the bundled catalogue into one of their own.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  await testMain();
}
