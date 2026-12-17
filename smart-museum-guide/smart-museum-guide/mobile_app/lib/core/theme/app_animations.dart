import 'package:flutter/material.dart';

class AppAnimations {
  // Durations
  static const Duration fast = Duration(milliseconds: 300);
  static const Duration medium = Duration(milliseconds: 600);
  static const Duration slow = Duration(milliseconds: 1000);
  static const Duration cinematic = Duration(milliseconds: 2000);

  // Curves
  static const Curve defaultCurve = Curves.easeInOut;
  static const Curve cinematicCurve = Curves.easeOutCubic;

  // Delays
  static const Duration initialDelay = Duration(milliseconds: 200);
  static const Duration staggerDelay = Duration(milliseconds: 100);
}
