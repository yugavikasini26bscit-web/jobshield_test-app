import 'package:material_ui/material_ui.dart';

/// Responsive viewport breakpoints following Material 3 window size classes.
enum ScreenSize { compact, medium, expanded }

abstract final class AppBreakpoints {
  static const double medium = 640;
  static const double expanded = 1040;
  static const double twoColumnForm = 860;

  static ScreenSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= expanded) return ScreenSize.expanded;
    if (width >= medium) return ScreenSize.medium;
    return ScreenSize.compact;
  }

  static bool isCompact(BuildContext context) =>
      of(context) == ScreenSize.compact;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= medium;

  static bool isExpanded(BuildContext context) =>
      of(context) == ScreenSize.expanded;
}

/// Centers content cleanly within a max readable width with responsive padding.
class AppResponsiveContainer extends StatelessWidget {
  const AppResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 1080,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final isWide = AppBreakpoints.isWide(context);
    final effectivePadding =
        padding ??
        (isWide
            ? const EdgeInsets.symmetric(horizontal: 28, vertical: 20)
            : const EdgeInsets.fromLTRB(20, 14, 20, 28));

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: effectivePadding, child: child),
      ),
    );
  }
}
