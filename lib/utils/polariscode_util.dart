/// PolarisCode Utility functions for responsive design and layout calculations.
library polariscode_util;

import 'package:flutter/material.dart';

/// Check if current context device is tablet size
bool isTablet(BuildContext context) {
  final double shortestSide = MediaQuery.of(context).size.shortestSide;
  return shortestSide >= 600;
}

/// Check if current context device is desktop/large display size
bool isDesktop(BuildContext context) {
  return MediaQuery.of(context).size.width >= 1024;
}

/// Check if current context device is mobile phone size
bool isMobile(BuildContext context) {
  return !isTablet(context) && !isDesktop(context);
}

/// Get screen height
double getScreenHeight(BuildContext context) {
  return MediaQuery.of(context).size.height;
}

/// Get screen width
double getScreenWidth(BuildContext context) {
  return MediaQuery.of(context).size.width;
}

/// Get safe area top padding (status bar height)
double getStatusBarHeight(BuildContext context) {
  return MediaQuery.of(context).padding.top;
}

/// Format numbers or currency helpers
String formatCurrency(num amount, {String symbol = '\$'}) {
  return '$symbol${amount.toStringAsFixed(2)}';
}
