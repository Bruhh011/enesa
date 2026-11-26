import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Titik patah lebar layar (dp).
class Breakpoints {
  Breakpoints._();

  /// >= nilai ini: bottom navigation diganti NavigationRail di sisi kiri.
  static const double rail = 720;

  /// >= nilai ini: rail diperlebar (ikon + label) dan layout dua panel aktif.
  static const double wide = 1000;

  /// Lebar maksimum konten halaman tab pada layar sangat lebar.
  static const double contentMax = 1200;

  /// Lebar maksimum form / halaman profil.
  static const double formMax = 720;

  /// Lebar maksimum halaman login / register.
  static const double narrowMax = 480;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get useRail => screenWidth >= Breakpoints.rail;
  bool get isExpanded => screenWidth >= Breakpoints.wide;

  /// Padding horizontal agar konten selebar [maxContent] dan berada di tengah.
  double sidePadding(double base, double maxContent) =>
      math.max(base, (screenWidth - maxContent) / 2);
}
