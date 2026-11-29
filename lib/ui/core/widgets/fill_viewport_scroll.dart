import 'package:material_ui/material_ui.dart';

/// At least as tall as the viewport, and scrolls when the content is taller
/// (large text). Lay [child] out as a Column with `spaceBetween`.
class FillViewportScroll extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: child,
        ),
      ),
    );
  }
}
