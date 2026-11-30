import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

/// Host side of `flutter drive`: writes what the on-device test reported
/// (the frame timings of the fps measurement) to `report.json` in
/// $NOISYCLASS_REPORT_DIR, or in build/integration_reports.
Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    if (data == null) return;
    final directory = Directory(
      Platform.environment['NOISYCLASS_REPORT_DIR'] ??
          'build/integration_reports',
    )..createSync(recursive: true);
    File('${directory.path}/report.json')
        .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(data));
  },
);
