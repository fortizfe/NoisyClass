import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Announces [message] to screen readers once when it appears and again
/// whenever [trigger] changes, where [sendsAnnouncement] says so: iOS,
/// macOS, Windows and Linux always (their readers do not reliably speak live
/// regions); on the web only assertive messages (its live regions are
/// polite); never on Android (its live region speaks).
class AnnounceOnChange extends StatefulWidget {
  const new({
    required this.message,
    required this.trigger,
    required this.child,
    this.assertiveness = Assertiveness.polite,
    this.announceOnAppear = true,
    super.key,
  });

  final String message;

  /// Assertive interrupts what the reader is saying (the noise alert).
  final Assertiveness assertiveness;

  /// Anything that should announce again when it changes (e.g. status and
  /// number of failed attempts).
  final Object trigger;

  /// False: silent when it appears, only [trigger] changes speak (the
  /// stars, plan 005: no "new star" at 0).
  final bool announceOnAppear;
  final Widget child;

  @override
  State<AnnounceOnChange> createState() => _AnnounceOnChangeState();
}

class _AnnounceOnChangeState extends State<AnnounceOnChange> {
  @override
  void initState() {
    super.initState();
    if (widget.announceOnAppear) _announceAfterFrame();
  }

  @override
  void didUpdateWidget(AnnounceOnChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) _announceAfterFrame();
  }

  void _announceAfterFrame() {
    if (!sendsAnnouncement(
      isWeb: kIsWeb,
      platform: defaultTargetPlatform,
      assertiveness: widget.assertiveness,
    )) {
      return;
    }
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

/// Whether [AnnounceOnChange] sends the announcement itself, on top of the
/// live region around the message.
bool sendsAnnouncement({
  required bool isWeb,
  required TargetPlatform platform,
  required Assertiveness assertiveness,
}) => isWeb
    ? assertiveness == Assertiveness.assertive
    : platform != TargetPlatform.android;
