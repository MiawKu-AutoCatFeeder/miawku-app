import 'package:flutter/material.dart';

/// Performance utilities for reducing rebuilds and optimizing rendering
class PerformanceUtils {
  /// Prevents unnecessary rebuilds by caching const values
  static const kDefaultIconSize = 24.0;
  static const kDefaultPadding = 16.0;
  static const kDefaultBorderRadius = 15.0;
  static const kCardElevation = 3.0;

  /// Reusable spacing widgets as const
  static const SizedBox verticalSpace4 = SizedBox(height: 4);
  static const SizedBox verticalSpace8 = SizedBox(height: 8);
  static const SizedBox verticalSpace12 = SizedBox(height: 12);
  static const SizedBox verticalSpace16 = SizedBox(height: 16);
  static const SizedBox verticalSpace20 = SizedBox(height: 20);
  static const SizedBox verticalSpace24 = SizedBox(height: 24);
  static const SizedBox verticalSpace32 = SizedBox(height: 32);

  static const SizedBox horizontalSpace8 = SizedBox(width: 8);
  static const SizedBox horizontalSpace12 = SizedBox(width: 12);
  static const SizedBox horizontalSpace16 = SizedBox(width: 16);
  static const SizedBox horizontalSpace20 = SizedBox(width: 20);

  /// Common padding as const
  static const EdgeInsets padding16 = EdgeInsets.all(16.0);
  static const EdgeInsets padding8 = EdgeInsets.all(8.0);
  static const EdgeInsets paddingHorizontal16 = EdgeInsets.symmetric(
    horizontal: 16.0,
  );
  static const EdgeInsets paddingVertical16 = EdgeInsets.symmetric(
    vertical: 16.0,
  );
  static const EdgeInsets paddingHorizontal8Vertical12 = EdgeInsets.symmetric(
    horizontal: 8.0,
    vertical: 12.0,
  );

  /// Common border radius
  static const BorderRadius borderRadius12 = BorderRadius.all(
    Radius.circular(12),
  );
  static const BorderRadius borderRadius15 = BorderRadius.all(
    Radius.circular(15),
  );
  static const BorderRadius borderRadius20 = BorderRadius.all(
    Radius.circular(20),
  );
}

/// Optimized empty widget for better performance than Container()
class Empty extends StatelessWidget {
  const Empty({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Cacheable divider
class CachedDivider extends StatelessWidget {
  final double thickness;
  final double height;

  const CachedDivider({super.key, this.thickness = 1.0, this.height = 16.0});

  @override
  Widget build(BuildContext context) {
    return Divider(thickness: thickness, height: height);
  }
}
