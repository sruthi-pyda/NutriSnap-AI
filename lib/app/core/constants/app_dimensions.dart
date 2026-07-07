import 'package:flutter/material.dart';

class AppDimensions {
  static const double padding = 24.0;
  static const double paddingSmall = 16.0;
  static const double paddingLarge = 32.0;
  static const double borderRadius = 14.0;
  static const double inputHeight = 56.0;
  static const double buttonHeight = 52.0;
}

class Responsive {
  static Size getScreenSize(BuildContext context) =>
      MediaQuery.of(context).size;

  static double getScreenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static double getScreenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static Orientation getOrientation(BuildContext context) =>
      MediaQuery.of(context).orientation;

  static double getResponsiveSize(
    BuildContext context,
    double small,
    double medium,
    double large,
  ) {
    final screenWidth = getScreenWidth(context);
    return screenWidth < 600 ? small : (screenWidth < 1000 ? medium : large);
  }

  static bool isPortrait(BuildContext context) =>
      MediaQuery.of(context).orientation == Orientation.portrait;

  static bool isLandscape(BuildContext context) =>
      MediaQuery.of(context).orientation == Orientation.landscape;
}
