import 'package:flutter/animation.dart';

/// Smart Student Card v2.0 design tokens — layout, spacing, radius, motion.
///
/// Fluid Grid for a 390px viewport, horizontal margin 16px, rhythm on a
/// 4px/8px scale. Low-contrast outlines instead of heavy shadows.
abstract final class AppDimensions {
  static const double pageMargin = 16;

  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 12;
  static const double spacingLg = 16;
  static const double spacingXl = 24;
  static const double spacingSection = 24;

  static const double radiusSm = 4;
  static const double radiusMd = 8;
  static const double radiusLg = 12;
  static const double radiusXl = 16;
  static const double radiusFull = 9999;

  static const double outlineWidth = 1;

  static const Duration motionStateChange = Duration(milliseconds: 120);
  static const Duration motionSurfaceEnter = Duration(milliseconds: 200);

  static const Curve motionEaseOut = Curves.easeOut;
  static const Curve motionSurfaceEnterCurve = Cubic(
    0.2,
    0,
    0,
    1,
  ); // cubic-bezier(0.2, 0, 0, 1)

  static const double iconButtonSize = 40;
  static const double avatarSize = 44;
  static const double logoSize = 64;
  static const double iconSizeSm = 18;
  static const double iconSize = 20;
  static const double badgeDotSize = 6;
  static const double badgeCountPaddingY = 2;
  static const double buttonHeight = 48;
  static const double inputHeight = 48;
  static const double appBarHeight = 56;
  static const double bottomNavHeight = 64;
}
