import 'package:material_ui/material_ui.dart';

/// Shared spacing, corner radius, and typographic helpers.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  static const EdgeInsets screenPadding = EdgeInsets.fromLTRB(20, 16, 20, 24);
}

abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius cardBorderRadius = BorderRadius.all(
    Radius.circular(lg),
  );
  static const BorderRadius inputBorderRadius = BorderRadius.all(
    Radius.circular(md),
  );
}
