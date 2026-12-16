import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/manual/widgets/manual_route.dart';
import 'package:noisyclass/ui/manual/widgets/manual_screen.dart';

/// Opens the teacher guide over whatever [context] shows (the start screen
/// or the settings). Closing it goes back there, focus included.
Future<void> showManual(BuildContext context) => Navigator.of(context).push(
  ManualRoute<void>(
    reduced: isReducedMotion(context),
    builder: (_) => const ManualScreen(),
  ),
);
