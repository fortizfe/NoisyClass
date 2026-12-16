import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_breakpoints.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/large_title_bar.dart';
import 'package:noisyclass/ui/core/widgets/pressable.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/manual/manual_section.dart';
import 'package:noisyclass/ui/manual/manual_sections.dart';
import 'package:noisyclass/ui/manual/widgets/manual_section_view.dart';
import 'package:noisyclass/ui/settings/widgets/settings_section.dart';

/// The teacher guide (plan 020, design.md §2): a fixed large title with
/// "Close", then one scrolling page with an index that jumps to each
/// section, in a reading column. Esc, Close and back close it.
class ManualScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ManualScreen> createState() => _ManualScreenState();
}

class _ManualScreenState extends State<ManualScreen> {
  final List<GlobalKey> _sectionKeys = [];

  void _jumpTo(int index, String title) {
    final target = _sectionKeys[index].currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: isReducedMotion(context) ? Duration.zero : MotionTokens.fade,
      curve: MotionTokens.fadeCurve,
    );
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        title,
        Directionality.of(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sections = manualSections(
      l10n,
      platform: defaultTargetPlatform,
      isWeb: kIsWeb,
    );
    while (_sectionKeys.length < sections.length) {
      _sectionKeys.add(GlobalKey());
    }
    final margin = AppBreakpoints.isExpanded(context)
        ? AppSpacing.screenExpanded
        : AppSpacing.screenCompact;

    Widget column(Widget child) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.manualMaxWidth),
        child: child,
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                Navigator.of(context).maybePop(),
          },
          // Holds the keys when no control has the focus, so Esc always
          // reaches the binding; Tab goes straight to Close.
          child: Focus(
            autofocus: true,
            skipTraversal: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                column(LargeTitleBar(title: l10n.manualTitle)),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      margin,
                      AppSpacing.xs,
                      margin,
                      AppSpacing.xxl,
                    ),
                    child: column(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _index(context, l10n, sections),
                          for (final (i, section) in sections.indexed)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xxl,
                              ),
                              child: ManualSectionView(
                                key: _sectionKeys[i],
                                section: section,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _index(
    BuildContext context,
    AppLocalizations l10n,
    List<ManualSection> sections,
  ) {
    // The label colour, not the accent: the accent on the group fill is
    // under 4.5:1 in light mode. The chevron says it goes somewhere.
    final style = Theme.of(context).textTheme.bodyLarge;
    final chevron = context.appColors.labelSecondary;
    return SettingsSection(
      title: l10n.manualIndexTitle,
      children: [
        for (final (i, section) in sections.indexed)
          Pressable(
            onPressed: () => _jumpTo(i, section.title),
            borderRadius: const BorderRadius.all(
              Radius.circular(AppRadii.control),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(section.title, style: style)),
                    const SizedBox(width: AppSpacing.xs),
                    ExcludeSemantics(
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: AppSpacing.controlIcon,
                        color: chevron,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
