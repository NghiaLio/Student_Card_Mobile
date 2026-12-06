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
  static const double iconSizeXs = 14;
  static const double iconSizeCompact = 16;
  static const double iconSizeSm = 18;
  static const double iconSize = 20;
  static const double iconSizeLg = 24;
  static const double badgeDotSize = 6;
  static const double badgeCountPaddingY = 2;
  static const double cardPhotoWidth = 64;
  static const double cardPhotoHeight = 80;
  static const double cardChipHeight = 32;
  static const double closeButtonSize = 32;
  static const double qrCodeSize = 160;
  static const double qrFinderOffset = 14;
  static const double barcodeWidth = 240;
  static const double barcodeHeight = 64;
  static const double vietqrSize = 176;
  static const double trackingWide = 1.6;
  static const double calendarDaySize = 32;
  static const double calendarMarkerOffset = 3;
  static const double buttonHeight = 48;
  static const double inputHeight = 48;
  static const double appBarHeight = 56;
  static const double bottomNavHeight = 64;
  static const double pinDotSize = 14;
  static const double pinDotBorderWidth = 2;
  static const double pinDotSpacing = 12;
  static const double pinRevealBoxWidth = 34;
  static const double pinRevealBoxHeight = 42;
  static const double pinRevealSpacing = 8;
  static const double pinKeypadHeight = 54;
  static const double pinKeypadMaxWidth = 312;
  static const double pinKeypadAspectRatio = 1.75;
  static const double pinBoxWidth = 44;
  static const double focusBorderWidth = 1.5;
  static const double loaderStrokeWidth = 2;
  static const double dialogMaxWidth = 380;
  static const double codeDialogMaxWidth = 400;
  static const double scanFrameSize = 208;
  static const double scanCornerRadius = 28;
  static const double scanCornerBorderWidth = 2;
  static const double viewfinderMinHeight = 340;
  static const double iconSizeXl = 36;
  static const double statusHeroSize = 64;
  static const double photoPreviewWidth = 144;
  static const double photoPreviewHeight = 192;
  static const double photoMaxUploadWidth = 180;
  static const double photoMaxUploadHeight = 240;
  static const double shimmerRowHeight = 68;
  static const double shimmerCardHeight = 80;
  static const double shimmerSlotHeight = 92;
  static const double chartHeight = 132;
  static const double chartAxisPadding = 6;
}
