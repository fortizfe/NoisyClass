import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Announces [message] to screen readers once when it appears and again
/// whenever [trigger] changes. iOS, macOS, Windows and Linux need this: their
/// readers do not reliably speak live regions. Android and the web already
/// speak the live region around the message, so nothing is sent there.
class AnnounceOnChange extends StatefulWidget {
  const new({
    required this.message,
    required this.trigger,
    required this.child,
    this.assertiveness = Assertiveness.polite,
    super.key,
  });

  final String message;

  /// Assertive interrupts what the reader is saying (the noise alert).
  final Assertiveness assertiveness;

  /// Anything that should announce again when it changes (e.g. status and
  /// number of failed attempts).
  final Object trigger;
  final Widget child;

  @override
  State<AnnounceOnChange> createState() => _AnnounceOnChangeState();
}

class _AnnounceOnChangeState extends State<AnnounceOnChange> {
  @override
  void initState() {
    super.initState();
    _announceAfterFrame();
  }

  @override
  void didUpdateWidget(AnnounceOnChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) _announceAfterFrame();
  }

  void _announceAfterFrame() {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.android) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          widget.message,
          Directionality.of(context),
          assertiveness: widget.assertiveness,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
