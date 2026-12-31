import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Elevated surface card with subtle border, soft shadow, and optional tap state.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.color,
    this.borderColor,
    this.showShadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final resolvedColor = color ?? theme.cardTheme.color ?? theme.colorScheme.surface;
    final resolvedBorder = borderColor ?? tokens.borderColor;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: resolvedColor,
        borderRadius: AppRadii.cardBorderRadius,
        border: Border.all(color: resolvedBorder, width: 1),
        boxShadow: showShadow ? tokens.cardShadow : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadii.cardBorderRadius,
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );
  }
}
