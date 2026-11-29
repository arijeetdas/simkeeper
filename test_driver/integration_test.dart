import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Driver for running integration tests with `flutter drive`, e.g. in
/// profile mode on a device with little free storage:
///   flutter drive --driver=test_driver/integration_test.dart \
///     --target=integration_test/app_test.dart --profile -d DEVICE_ID
///
/// Screenshots taken with `binding.takeScreenshot(name)` are written to
/// docs/screenshots/NAME.png.
Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    final file = File('docs/screenshots/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
    return true;
  },
);
