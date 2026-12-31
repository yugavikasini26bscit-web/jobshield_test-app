import 'package:material_ui/material_ui.dart';

import '../theme/app_typography.dart';

/// Reusable themed surface card with optional tap interaction and custom padding.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = Card(
      color: color ?? theme.cardTheme.color,
      shape: borderColor != null
          ? RoundedRectangleBorder(
              borderRadius: AppRadii.cardBorderRadius,
              side: BorderSide(color: borderColor!),
            )
          : null,
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            )
          : Padding(padding: padding, child: child),
    );
    return card;
  }
}
