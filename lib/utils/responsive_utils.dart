import 'package:flutter/material.dart';

double getResponsiveFontSize(BuildContext context, double base) {
  final double width = MediaQuery.sizeOf(context).width;
  double scale = 1.0;
  if (width >= 1024) {
    scale = 1.3;
  } else if (width >= 600) {
    scale = 1.15;
  }
  return base * scale;
}

double getResponsiveIconSize(BuildContext context, double base) {
  final double width = MediaQuery.sizeOf(context).width;
  double scale = 1.0;
  if (width >= 1024) {
    scale = 1.25;
  } else if (width >= 600) {
    scale = 1.1;
  }
  return base * scale;
}
