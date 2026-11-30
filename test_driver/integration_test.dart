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
    final screenshots = data.remove('screenshots');
    if (screenshots is Map<String, dynamic>) {
      for (final MapEntry(:key, :value) in screenshots.entries) {
        File('${directory.path}/$key.png')
            .writeAsBytesSync(base64Decode(value as String));
      }
    }
    if (data.isNotEmpty) {
      File('${directory.path}/report.json')
          .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(data));
    }
  },
);
